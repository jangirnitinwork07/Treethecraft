"""Image storage (Supports Local & Cloudinary automatically)."""
import os
import re
import uuid
from pathlib import Path

import cloudinary
import cloudinary.uploader
from fastapi import HTTPException, UploadFile, status
from starlette.concurrency import run_in_threadpool

from .config import settings

_CHUNK = 1024 * 1024


def detect_image_type(head: bytes) -> str | None:
    """Detect the real type from the file's first bytes (don't trust the filename)."""
    if head.startswith(b"\xff\xd8\xff"):
        return "jpg"
    if head.startswith(b"\x89PNG\r\n\x1a\n"):
        return "png"
    if head[:4] == b"RIFF" and head[8:12] == b"WEBP":
        return "webp"
    return None


async def read_image_upload(file: UploadFile) -> tuple[bytes, str]:
    """Read an upload with a size cap and validate it is a JPEG/PNG/WebP image."""
    data = bytearray()
    while True:
        chunk = await file.read(_CHUNK)
        if not chunk:
            break
        data.extend(chunk)
        if len(data) > settings.max_upload_bytes:
            raise HTTPException(
                status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
                f"Image is larger than {settings.max_upload_bytes // (1024 * 1024)} MB",
            )
    if not data:
        raise HTTPException(status.HTTP_400_BAD_REQUEST, "The uploaded file is empty")
    ext = detect_image_type(bytes(data[:16]))
    if ext is None:
        raise HTTPException(
            status.HTTP_415_UNSUPPORTED_MEDIA_TYPE,
            "Only JPEG, PNG or WebP images are allowed",
        )
    return bytes(data), ext


class LocalImageStorage:
    url_prefix = "/uploads"

    def __init__(self, root: Path) -> None:
        self.root = root

    async def save(self, data: bytes, ext: str, folder: str) -> str:
        target_dir = self.root / folder
        name = f"{uuid.uuid4().hex}.{ext}"

        def _write() -> None:
            target_dir.mkdir(parents=True, exist_ok=True)
            (target_dir / name).write_bytes(data)

        await run_in_threadpool(_write)
        return f"{self.url_prefix}/{folder}/{name}"

    async def delete(self, url: str | None) -> None:
        if not url or not url.startswith(self.url_prefix + "/"):
            return
        relative = url[len(self.url_prefix) + 1 :]
        path = (self.root / relative).resolve()
        if self.root.resolve() not in path.parents:
            return

        def _unlink() -> None:
            try:
                path.unlink()
            except FileNotFoundError:
                pass

        await run_in_threadpool(_unlink)


class CloudinaryImageStorage:
    def __init__(self, cloudinary_url: str) -> None:
        cloudinary.config(cloudinary_url=cloudinary_url, secure=True)

    async def save(self, data: bytes, ext: str, folder: str) -> str:
        public_id = uuid.uuid4().hex

        def _upload() -> str:
            res = cloudinary.uploader.upload(
                data,
                folder=f"treethecraft/{folder}",
                public_id=public_id,
                resource_type="image",
            )
            return res["secure_url"]

        return await run_in_threadpool(_upload)

    async def delete(self, url: str | None) -> None:
        if not url or "://cloudinary.com" not in url:
            return
        match = re.search(r"/upload/(?:v\d+/)?(.+)\.[a-zA-Z0-9]+$", url)
        if not match:
            return
        public_id = match.group(1)

        def _destroy() -> None:
            try:
                cloudinary.uploader.destroy(public_id, resource_type="image")
            except Exception:
                pass

        await run_in_threadpool(_destroy)


_cloudinary_url = os.getenv("CLOUDINARY_URL", "").strip()
_storage = (
    CloudinaryImageStorage(_cloudinary_url)
    if _cloudinary_url
    else LocalImageStorage(settings.upload_dir)
)


def get_storage():
    return _storage
