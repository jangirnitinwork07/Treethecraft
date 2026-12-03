import re
from typing import Optional

from fastapi import APIRouter, Depends, HTTPException, Query, Response, status

from ..auth import require_admin
from ..database import get_db
from ..schemas import (
    Category,
    PaintingCreate,
    PaintingOut,
    PaintingStatus,
    PaintingStatusUpdate,
    PaintingUpdate,
)
from ..storage import get_storage
from ..utils import parse_object_id, serialize, utcnow

router = APIRouter(prefix="/api/paintings", tags=["paintings"])


async def _get_or_404(painting_id: str) -> dict:
    doc = await get_db().paintings.find_one({"_id": parse_object_id(painting_id, "Painting")})
    if doc is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Painting not found")
    return doc


async def _delete_image_if_unused(image_url: str) -> None:
    """Remove an image file unless an order still shows it."""
    db = get_db()
    if await db.paintings.count_documents({"image_url": image_url}, limit=1):
        return
    if await db.orders.count_documents({"items.image_url": image_url}, limit=1):
        return
    await get_storage().delete(image_url)


# ------------------------------------------------------------------ public
@router.get("", response_model=list[PaintingOut])
async def list_paintings(
    category: Optional[Category] = None,
    status_: Optional[PaintingStatus] = Query(default=None, alias="status"),
    search: Optional[str] = Query(default=None, max_length=100),
) -> list[dict]:
    query: dict = {}
    if category:
        query["category"] = category.value
    if status_:
        query["status"] = status_.value
    if search:
        query["title"] = {"$regex": re.escape(search), "$options": "i"}
    cursor = get_db().paintings.find(query).sort("created_at", -1)
    return [serialize(d) async for d in cursor]


@router.get("/{painting_id}", response_model=PaintingOut)
async def get_painting(painting_id: str) -> dict:
    return serialize(await _get_or_404(painting_id))


# ------------------------------------------------------------------ admin
@router.post(
    "",
    response_model=PaintingOut,
    status_code=status.HTTP_201_CREATED,
    dependencies=[Depends(require_admin)],
)
async def create_painting(body: PaintingCreate) -> dict:
    now = utcnow()
    doc = body.model_dump(mode="json")
    doc.update(created_at=now, updated_at=now)
    result = await get_db().paintings.insert_one(doc)
    doc["_id"] = result.inserted_id
    return serialize(doc)


@router.put("/{painting_id}", response_model=PaintingOut, dependencies=[Depends(require_admin)])
async def update_painting(painting_id: str, body: PaintingUpdate) -> dict:
    existing = await _get_or_404(painting_id)
    changes = body.model_dump(mode="json", exclude_unset=True)
    # `year` may be cleared explicitly; other fields can't be null.
    changes = {k: v for k, v in changes.items() if v is not None or k == "year"}
    if not changes:
        return serialize(existing)
    changes["updated_at"] = utcnow()
    await get_db().paintings.update_one({"_id": existing["_id"]}, {"$set": changes})

    old_image = existing.get("image_url")
    if "image_url" in changes and changes["image_url"] != old_image and old_image:
        await _delete_image_if_unused(old_image)

    return serialize(await _get_or_404(painting_id))


@router.patch(
    "/{painting_id}/status", response_model=PaintingOut, dependencies=[Depends(require_admin)]
)
async def set_painting_status(painting_id: str, body: PaintingStatusUpdate) -> dict:
    existing = await _get_or_404(painting_id)
    await get_db().paintings.update_one(
        {"_id": existing["_id"]},
        {"$set": {"status": body.status.value, "updated_at": utcnow()}},
    )
    return serialize(await _get_or_404(painting_id))


@router.delete(
    "/{painting_id}",
    status_code=status.HTTP_204_NO_CONTENT,
    response_class=Response,
    dependencies=[Depends(require_admin)],
)
async def delete_painting(painting_id: str) -> Response:
    existing = await _get_or_404(painting_id)
    await get_db().paintings.delete_one({"_id": existing["_id"]})
    if existing.get("image_url"):
        await _delete_image_if_unused(existing["image_url"])
    return Response(status_code=status.HTTP_204_NO_CONTENT)
