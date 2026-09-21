"""
Ingestion service — handles everything about getting an uploaded file
safely into storage. Text extraction and chunking are separate
services, added in later steps of the ingestion pipeline.

save_file() uploads to Supabase Storage rather than writing to local
disk — see storage_service.py's module docstring for why. The
returned "path" is a Supabase Storage object key (e.g.
"<document_id>.pdf"), not a local filesystem path; Document.file_path
stores this same string, its meaning just changed from "where on this
machine's disk" to "where in the storage bucket."
"""

import io
import uuid
from pathlib import Path

from fastapi import HTTPException, UploadFile

from app.config import settings
from app.services import storage_service

ALLOWED_EXTENSIONS = {".pdf", ".docx", ".xlsx", ".csv"}


def validate_file(file: UploadFile) -> str:
    """
    Confirms the uploaded file has an allowed extension.
    Returns the lowercase extension (e.g. ".pdf") for reuse by the caller.
    Raises HTTPException(400) if invalid.
    """
    suffix = Path(file.filename or "").suffix.lower()
    if suffix not in ALLOWED_EXTENSIONS:
        raise HTTPException(
            status_code=400,
            detail=f"Unsupported file type '{suffix}'. Allowed: {sorted(ALLOWED_EXTENSIONS)}",
        )
    return suffix


def save_file(file: UploadFile, document_id: uuid.UUID, suffix: str) -> str:
    """
    Reads the uploaded file in chunks (so large files don't get fully
    buffered from the network connection at once — though the
    accumulated buffer IS held in memory before the single upload
    call, since Supabase Storage's client doesn't support true
    streaming upload; fine at this app's file-size scale), enforcing
    the max size limit as it goes. Returns the Supabase Storage object
    path the file was uploaded to.
    """
    max_bytes = settings.max_upload_size_mb * 1024 * 1024

    buffer = io.BytesIO()
    size = 0
    while chunk := file.file.read(1024 * 1024):
        size += len(chunk)
        if size > max_bytes:
            raise HTTPException(
                status_code=400,
                detail=f"File exceeds max size of {settings.max_upload_size_mb}MB",
            )
        buffer.write(chunk)

    destination_path = f"{document_id}{suffix}"
    storage_service.upload_file(destination_path, buffer.getvalue())

    return destination_path