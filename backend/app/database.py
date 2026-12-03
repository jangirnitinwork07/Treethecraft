"""MongoDB connection (Motor async driver)."""
from motor.motor_asyncio import AsyncIOMotorClient, AsyncIOMotorDatabase

from .config import settings

_client: AsyncIOMotorClient | None = None
_db: AsyncIOMotorDatabase | None = None


async def connect_to_mongo() -> None:
    global _client, _db
    # tz_aware=True so datetimes come back as UTC-aware and serialize with a timezone.
    _client = AsyncIOMotorClient(settings.mongo_uri, tz_aware=True)
    _db = _client[settings.mongo_db]

    # Fail fast with a clear message if MongoDB is not reachable.
    await _client.admin.command("ping")

    await _db.paintings.create_index([("status", 1), ("category", 1)])
    await _db.paintings.create_index([("created_at", -1)])
    await _db.orders.create_index([("created_at", -1)])
    await _db.orders.create_index([("status", 1)])
    await _db.commissions.create_index([("created_at", -1)])
    await _db.commissions.create_index([("status", 1)])


async def close_mongo_connection() -> None:
    global _client, _db
    if _client is not None:
        _client.close()
    _client = None
    _db = None


def get_db() -> AsyncIOMotorDatabase:
    if _db is None:
        raise RuntimeError("Database is not connected")
    return _db
