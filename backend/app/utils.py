"""Small helpers shared by the routers."""
from datetime import datetime, timezone
from typing import Any

from bson import ObjectId
from bson.errors import InvalidId
from fastapi import HTTPException, status


def utcnow() -> datetime:
    return datetime.now(timezone.utc)


def parse_object_id(value: str, what: str = "Item") -> ObjectId:
    """Turn a string id into an ObjectId, or answer 404 (not 500) when it is malformed."""
    try:
        return ObjectId(value)
    except (InvalidId, TypeError):
        raise HTTPException(status.HTTP_404_NOT_FOUND, f"{what} not found")


def serialize(doc: dict[str, Any]) -> dict[str, Any]:
    """Mongo document -> dict with a string `id` instead of `_id`."""
    out = dict(doc)
    out["id"] = str(out.pop("_id"))
    return out
