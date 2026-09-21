"""
Storage service — abstracts document file storage behind Supabase
Storage instead of the local filesystem.

Why this exists: Render's free-tier web services have an ephemeral
filesystem — anything written to local disk is wiped on every
spin-down (which happens after just 15 minutes of inactivity), not
just on redeploy. Local disk storage was never viable for a real
deployment; this replaces it with Supabase Storage, which persists
independently of the backend process's lifecycle.

Uses the service_role key (server-side only, never exposed to the
frontend) so the backend can read/write regardless of Row Level
Security policies on the bucket — RBAC for documents is already
enforced at the application layer (require_role, access_level), so
the storage layer doesn't need to duplicate that logic.
"""

import tempfile

from app.config import settings

_client = None


def _get_client():
    global _client
    if _client is None:
        from supabase import create_client

        _client = create_client(settings.supabase_url, settings.supabase_service_role_key)
    return _client


def upload_file(destination_path: str, file_bytes: bytes) -> None:
    """
    Uploads bytes to the configured bucket at `destination_path`.
    upsert=true so replacing a document (see documents.py's
    /replace endpoint) never fails on an already-existing path,
    though in practice destination_path always includes a fresh
    document UUID so collisions shouldn't occur anyway.
    """
    client = _get_client()
    bucket = client.storage.from_(settings.supabase_storage_bucket)
    bucket.upload(
        path=destination_path,
        file=file_bytes,
        file_options={"upsert": "true"},
    )


def download_file(source_path: str) -> bytes:
    """Downloads and returns the raw bytes stored at `source_path`."""
    client = _get_client()
    bucket = client.storage.from_(settings.supabase_storage_bucket)
    return bucket.download(source_path)


def download_to_temp_file(source_path: str, suffix: str) -> str:
    """
    Downloads to a local temporary file and returns its path. Used
    only where a downstream library (PDF/DOCX extraction) requires a
    real filesystem path rather than raw bytes — the caller is
    responsible for deleting this temp file once done with it.
    """
    file_bytes = download_file(source_path)
    tmp = tempfile.NamedTemporaryFile(delete=False, suffix=suffix)
    tmp.write(file_bytes)
    tmp.close()
    return tmp.name


def delete_file(path: str) -> None:
    client = _get_client()
    bucket = client.storage.from_(settings.supabase_storage_bucket)
    bucket.remove([path])