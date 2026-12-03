import re
from typing import Optional

from fastapi import APIRouter, Depends, HTTPException, Query, status

from ..auth import require_admin
from ..database import get_db
from ..schemas import (
    OrderCreate,
    OrderOut,
    OrderStatus,
    OrderStatusUpdate,
    PaymentMethod,
    PaymentStatus,
)
from ..utils import parse_object_id, serialize, utcnow

router = APIRouter(prefix="/api/orders", tags=["orders"])


def _digits(phone: str) -> str:
    return re.sub(r"\D", "", phone)


@router.post("", response_model=OrderOut, status_code=status.HTTP_201_CREATED)
async def create_order(body: OrderCreate) -> dict:
    """Place an order for one or more original paintings.

    Each painting is one-of-a-kind, so they are marked `sold` atomically when the
    order is placed. If any painting was sold in the meantime, nothing changes and
    the buyer gets a 409 with the painting's title.
    """
    db = get_db()

    # De-duplicate while keeping order.
    ids = list(dict.fromkeys(parse_object_id(pid, "Painting") for pid in body.painting_ids))
    docs = {d["_id"]: d async for d in db.paintings.find({"_id": {"$in": ids}})}
    missing = [i for i in ids if i not in docs]
    if missing:
        raise HTTPException(
            status.HTTP_404_NOT_FOUND,
            "One or more paintings in your cart no longer exist. Please refresh your cart.",
        )

    unavailable = [docs[i]["title"] for i in ids if docs[i]["status"] != "available"]
    if unavailable:
        raise HTTPException(
            status.HTTP_409_CONFLICT,
            f"Sorry, already sold: {', '.join(unavailable)}. Please remove it from your cart.",
        )

    now = utcnow()
    reserved = []
    try:
        for oid in ids:
            res = await db.paintings.update_one(
                {"_id": oid, "status": "available"},
                {"$set": {"status": "sold", "updated_at": now}},
            )
            if res.modified_count == 0:
                raise HTTPException(
                    status.HTTP_409_CONFLICT,
                    f"Sorry, '{docs[oid]['title']}' was just sold. Please remove it from your cart.",
                )
            reserved.append(oid)

        items = [
            {
                "painting_id": str(oid),
                "title": docs[oid]["title"],
                "price": docs[oid]["price"],
                "image_url": docs[oid]["image_url"],
                "dimensions": docs[oid]["dimensions"],
                "category": docs[oid]["category"],
            }
            for oid in ids
        ]

        # Mock payment: UPI/Razorpay orders that came back with a reference are
        # marked paid. Replace this with real signature verification when you
        # integrate Razorpay (see README).
        paid = body.payment_method != PaymentMethod.cod and bool(body.payment_reference)

        order = {
            "buyer_name": body.buyer_name.strip(),
            "phone": body.phone.strip(),
            "email": str(body.email),
            "shipping_address": body.shipping_address.model_dump(mode="json"),
            "items": items,
            "total": sum(i["price"] for i in items),
            "payment_method": body.payment_method.value,
            "payment_status": (PaymentStatus.paid if paid else PaymentStatus.pending).value,
            "payment_reference": body.payment_reference,
            "notes": body.notes,
            "status": OrderStatus.pending.value,
            "created_at": now,
            "updated_at": now,
        }
        result = await db.orders.insert_one(order)
        order["_id"] = result.inserted_id
        return serialize(order)
    except Exception:
        # Put back anything we marked sold for this failed order.
        if reserved:
            await db.paintings.update_many(
                {"_id": {"$in": reserved}},
                {"$set": {"status": "available", "updated_at": utcnow()}},
            )
        raise


@router.get("/track/{order_id}", response_model=OrderOut)
async def track_order(order_id: str, phone: str = Query(min_length=6, max_length=20)) -> dict:
    """Public lookup for a buyer's own order; the phone number must match.

    `order_id` may be the full 24-character id or the short reference shown to
    buyers (its last 6–23 characters, with or without a leading '#').
    """
    ref = order_id.strip().lstrip("#").lower()
    wanted = _digits(phone)[-10:]

    def _matches(doc: Optional[dict]) -> bool:
        return doc is not None and _digits(doc["phone"])[-10:] == wanted

    db = get_db()
    if len(ref) == 24:
        doc = await db.orders.find_one({"_id": parse_object_id(ref, "Order")})
        if _matches(doc):
            return serialize(doc)
    elif 6 <= len(ref) < 24 and re.fullmatch(r"[0-9a-f]+", ref):
        cursor = db.orders.find(
            {"$expr": {"$regexMatch": {"input": {"$toString": "$_id"}, "regex": f"{ref}$"}}}
        ).sort("created_at", -1)
        async for doc in cursor:
            if _matches(doc):
                return serialize(doc)
    raise HTTPException(status.HTTP_404_NOT_FOUND, "Order not found")


# ------------------------------------------------------------------ admin
@router.get("", response_model=list[OrderOut], dependencies=[Depends(require_admin)])
async def list_orders(
    status_: Optional[OrderStatus] = Query(default=None, alias="status"),
) -> list[dict]:
    query = {"status": status_.value} if status_ else {}
    cursor = get_db().orders.find(query).sort("created_at", -1)
    return [serialize(d) async for d in cursor]


@router.patch(
    "/{order_id}/status", response_model=OrderOut, dependencies=[Depends(require_admin)]
)
async def update_order_status(order_id: str, body: OrderStatusUpdate) -> dict:
    db = get_db()
    oid = parse_object_id(order_id, "Order")
    existing = await db.orders.find_one({"_id": oid})
    if existing is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Order not found")

    old, new = existing["status"], body.status.value
    if old == new:
        return serialize(existing)
    if old == OrderStatus.cancelled.value:
        raise HTTPException(
            status.HTTP_409_CONFLICT, "A cancelled order can't be reopened. Ask the buyer to order again."
        )

    changes: dict = {"status": new, "updated_at": utcnow()}
    if new == OrderStatus.delivered.value and existing["payment_method"] == PaymentMethod.cod.value:
        changes["payment_status"] = PaymentStatus.paid.value  # cash collected on delivery
    await db.orders.update_one({"_id": oid}, {"$set": changes})

    if new == OrderStatus.cancelled.value:
        # Cancelling releases the paintings back to the gallery.
        painting_ids = [parse_object_id(i["painting_id"]) for i in existing["items"]]
        await db.paintings.update_many(
            {"_id": {"$in": painting_ids}, "status": "sold"},
            {"$set": {"status": "available", "updated_at": utcnow()}},
        )

    return serialize(await db.orders.find_one({"_id": oid}))
