from typing import Optional

from fastapi import APIRouter, Depends, HTTPException, Query, status

from ..auth import require_admin
from ..database import get_db
from ..schemas import CommissionCreate, CommissionOut, CommissionStatus, CommissionStatusUpdate
from ..utils import parse_object_id, serialize, utcnow

router = APIRouter(prefix="/api/commissions", tags=["commissions"])


@router.post("", response_model=CommissionOut, status_code=status.HTTP_201_CREATED)
async def create_commission(body: CommissionCreate) -> dict:
    now = utcnow()
    doc = body.model_dump(mode="json")
    doc.update(status=CommissionStatus.new.value, created_at=now, updated_at=now)
    result = await get_db().commissions.insert_one(doc)
    doc["_id"] = result.inserted_id
    return serialize(doc)


@router.get("", response_model=list[CommissionOut], dependencies=[Depends(require_admin)])
async def list_commissions(
    status_: Optional[CommissionStatus] = Query(default=None, alias="status"),
) -> list[dict]:
    query = {"status": status_.value} if status_ else {}
    cursor = get_db().commissions.find(query).sort("created_at", -1)
    return [serialize(d) async for d in cursor]


@router.patch(
    "/{commission_id}/status",
    response_model=CommissionOut,
    dependencies=[Depends(require_admin)],
)
async def update_commission_status(commission_id: str, body: CommissionStatusUpdate) -> dict:
    db = get_db()
    oid = parse_object_id(commission_id, "Commission")
    res = await db.commissions.update_one(
        {"_id": oid}, {"$set": {"status": body.status.value, "updated_at": utcnow()}}
    )
    if res.matched_count == 0:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Commission not found")
    return serialize(await db.commissions.find_one({"_id": oid}))
