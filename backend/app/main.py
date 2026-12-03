"""TreeTheCraft API — FastAPI entry point.

Run from the backend/ folder:
    uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
Interactive docs: http://localhost:8000/docs
"""
import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles

from .config import settings
from .database import close_mongo_connection, connect_to_mongo
from .routers import admin, auth, commissions, orders, paintings, uploads

logger = logging.getLogger("treethecraft")


@asynccontextmanager
async def lifespan(_: FastAPI):
    settings.upload_dir.mkdir(parents=True, exist_ok=True)
    await connect_to_mongo()
    if settings.admin_password in {"admin123", "change-this-password"}:
        logger.warning("Using a default ADMIN_PASSWORD — set your own in backend/.env")
    if settings.jwt_secret.startswith(("dev-only", "replace-with")):
        logger.warning("Using a default JWT_SECRET — set your own in backend/.env")
    yield
    await close_mongo_connection()


app = FastAPI(
    title="TreeTheCraft API",
    description="Original paintings, custom commissions and the artist's admin panel.",
    version="1.0.0",
    lifespan=lifespan,
)

# The app sends the admin token in an Authorization header (no cookies), so
# credentials stay off. CORS_ORIGINS in .env adds to the defaults below; set it
# to "*" to allow any origin (handy for development).
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    # Live Firebase Hosting site + any localhost / 127.0.0.1 port (flutter run -d chrome).
    allow_origin_regex=settings.cors_origin_regex,
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Uploaded images: http://<host>:8000/uploads/<folder>/<file>
settings.upload_dir.mkdir(parents=True, exist_ok=True)
app.mount("/uploads", StaticFiles(directory=settings.upload_dir), name="uploads")

app.include_router(auth.router)
app.include_router(paintings.router)
app.include_router(orders.router)
app.include_router(commissions.router)
app.include_router(uploads.router)
app.include_router(admin.router)


@app.get("/", tags=["health"])
async def root() -> dict:
    return {"name": "TreeTheCraft API", "status": "ok", "docs": "/docs"}
