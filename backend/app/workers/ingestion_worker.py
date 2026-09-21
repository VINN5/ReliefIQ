"""
Ingestion worker — orchestrates the pipeline stages for a single
document. It does NOT know how extraction/chunking/embedding actually
work internally; it just calls each service in order and updates status.

Branches on doc_type early: spreadsheets (.xlsx/.csv) go through a
structurally different path than prose documents (.pdf/.docx) — see
_process_spreadsheet vs _process_prose_document. Both converge back to
the same DocumentChunk + embedding + READY flow, so retrieval doesn't
need to know which path a document took.

File storage: documents live in Supabase Storage (see
storage_service.py), not local disk. For prose documents, the file is
downloaded to a TEMPORARY local file before extraction — the
extraction_service library needs a real filesystem path — and that
temp file is always deleted afterward, success or failure. Spreadsheets
are parsed directly from downloaded bytes, no temp file needed.

Runs as a FastAPI BackgroundTask, so it must open its own DB session —
the request's session is already closed by the time this runs.
"""

import logging
import os
import uuid

from app.database import SessionLocal
from app.models.chunk import DocumentChunk
from app.models.document import Document, DocumentStatus
from app.models.spreadsheet_table import SpreadsheetTable
from app.services import (
    chunking_service,
    embedding_service,
    extraction_service,
    spreadsheet_service,
    storage_service,
)
from app.services.content_safety import strip_prompt_injection

logger = logging.getLogger(__name__)

_SPREADSHEET_TYPES = {"xlsx", "csv"}


def process_document(document_id: uuid.UUID) -> None:
    db = SessionLocal()
    try:
        document = db.get(Document, document_id)
        if document is None:
            logger.warning("process_document: document %s not found", document_id)
            return

        try:
            if document.doc_type in _SPREADSHEET_TYPES:
                chunk_rows = _process_spreadsheet(db, document)
            else:
                chunk_rows = _process_prose_document(db, document)

            if chunk_rows is None:
                # Signals REQUIRES_OCR / empty-content — status is
                # already set, nothing more to do here.
                return

            document.status = DocumentStatus.EMBEDDING.value
            db.commit()

            embeddings = embedding_service.embed_texts([row.content for row in chunk_rows])
            for row, vector in zip(chunk_rows, embeddings):
                row.embedding = vector
            db.commit()

            document.status = DocumentStatus.READY.value
            db.commit()

        except Exception:
            logger.exception("Ingestion pipeline failed for document %s", document_id)
            document.status = DocumentStatus.FAILED.value
            db.commit()

    finally:
        db.close()


def _process_prose_document(db, document: Document) -> list[DocumentChunk] | None:
    """
    PDF/DOCX path. document.file_path is a Supabase Storage object key
    (not a local path) — downloaded to a temp file so
    extraction_service can work with an unmodified local-path-based
    API, then the temp file is always removed.
    """
    document.status = DocumentStatus.EXTRACTING.value
    db.commit()

    suffix = f".{document.doc_type}"
    temp_path = storage_service.download_to_temp_file(document.file_path, suffix)
    try:
        pages = extraction_service.extract(temp_path, document.doc_type)
    finally:
        os.unlink(temp_path)

    if extraction_service.is_extraction_empty(pages):
        document.status = DocumentStatus.REQUIRES_OCR.value
        db.commit()
        return None

    document.extracted_pages = [{"page": p.page_number, "text": p.text} for p in pages]
    document.status = DocumentStatus.EXTRACTED.value
    db.commit()

    document.status = DocumentStatus.CHUNKING.value
    db.commit()

    db.query(DocumentChunk).filter(DocumentChunk.document_id == document.id).delete()

    chunks = chunking_service.chunk_pages(document.extracted_pages)
    chunk_rows = [
        DocumentChunk(
            document_id=document.id,
            chunk_index=index,
            content=chunk.content,
            page_number=chunk.page_number,
            section_heading=chunk.section_heading,
        )
        for index, chunk in enumerate(chunks)
    ]
    db.add_all(chunk_rows)
    document.status = DocumentStatus.CHUNKED.value
    db.commit()
    return chunk_rows


def _process_spreadsheet(db, document: Document) -> list[DocumentChunk]:
    """
    Spreadsheet path. Downloaded directly as bytes from Supabase
    Storage — no temp file needed, since spreadsheet_service already
    works from raw bytes.
    """
    document.status = DocumentStatus.EXTRACTING.value
    db.commit()

    file_bytes = storage_service.download_file(document.file_path)

    tables = spreadsheet_service.parse_spreadsheet(file_bytes, document.doc_type, document.title)

    if not tables:
        document.status = DocumentStatus.REQUIRES_OCR.value
        db.commit()
        return None

    document.status = DocumentStatus.EXTRACTED.value
    db.commit()

    document.status = DocumentStatus.CHUNKING.value
    db.commit()

    db.query(SpreadsheetTable).filter(SpreadsheetTable.document_id == document.id).delete()
    db.query(DocumentChunk).filter(DocumentChunk.document_id == document.id).delete()

    chunk_rows = []
    for index, table in enumerate(tables):
        db.add(
            SpreadsheetTable(
                document_id=document.id,
                sheet_name=table.sheet_name,
                headers=table.headers,
                rows=table.rows,
                row_count=len(table.rows),
            )
        )

        raw_content = spreadsheet_service.render_table_markdown(table)
        safe_content = strip_prompt_injection(raw_content, source="ingestion")

        chunk_rows.append(
            DocumentChunk(
                document_id=document.id,
                chunk_index=index,
                content=safe_content,
                page_number=None,
                section_heading=table.sheet_name,
            )
        )

    db.add_all(chunk_rows)
    document.status = DocumentStatus.CHUNKED.value
    db.commit()
    return chunk_rows