from fastapi import APIRouter, Depends

from ..auth import require_admin
from ..database import get_db
from ..schemas import DashboardStats

router = APIRouter(prefix="/api/admin", tags=["admin"], dependencies=[Depends(require_admin)])


@router.get("/stats", response_model=DashboardStats)
async def dashboard_stats() -> DashboardStats:
    db = get_db()
    revenue_rows = await db.orders.aggregate(
        [
            {"$match": {"status": {"$ne": "cancelled"}}},
            {"$group": {"_id": None, "total": {"$sum": "$total"}}},
        ]
    ).to_list(length=1)

    return DashboardStats(
        total_paintings=await db.paintings.count_documents({}),
        available_paintings=await db.paintings.count_documents({"status": "available"}),
        sold_paintings=await db.paintings.count_documents({"status": "sold"}),
        total_orders=await db.orders.count_documents({}),
        pending_orders=await db.orders.count_documents({"status": "pending"}),
        pending_commissions=await db.commissions.count_documents(
            {"status": {"$in": ["new", "in_progress"]}}
        ),
        new_commissions=await db.commissions.count_documents({"status": "new"}),
        revenue=revenue_rows[0]["total"] if revenue_rows else 0,
    )
