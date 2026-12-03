"""Application settings, read from environment variables (and a .env file)."""
import os
from pathlib import Path

from dotenv import load_dotenv

BASE_DIR = Path(__file__).resolve().parent.parent  # backend/
load_dotenv(BASE_DIR / ".env")


def _resolve_dir(value: str) -> Path:
    path = Path(value)
    return path if path.is_absolute() else BASE_DIR / path


class Settings:
    def __init__(self) -> None:
        self.mongo_uri: str = os.getenv("MONGO_URI", "mongodb://localhost:27017")
        self.mongo_db: str = os.getenv("MONGO_DB", "treethecraft")

        self.admin_username: str = os.getenv("ADMIN_USERNAME", "admin")
        self.admin_password: str = os.getenv("ADMIN_PASSWORD", "admin123")

        self.jwt_secret: str = os.getenv("JWT_SECRET", "dev-only-secret-change-me")
        self.jwt_algorithm: str = "HS256"
        self.jwt_expire_minutes: int = int(os.getenv("JWT_EXPIRE_MINUTES", "720"))

        # Always allowed: the live Firebase Hosting domains and local development.
        default_origins = [
            "https://treethecraft-68cc0.web.app",
            "https://treethecraft-68cc0.firebaseapp.com",
            "http://localhost",
            "http://127.0.0.1",
        ]
        extra = [o.strip() for o in os.getenv("CORS_ORIGINS", "").split(",") if o.strip()]
        self.cors_origins: list[str] = ["*"] if "*" in extra else list(dict.fromkeys(default_origins + extra))
        # localhost / 127.0.0.1 on any port (Flutter web dev server picks a random one).
        self.cors_origin_regex: str = r"^https?://(localhost|127\.0\.0\.1)(:\d+)?$"

        self.upload_dir: Path = _resolve_dir(os.getenv("UPLOAD_DIR", "uploads"))
        self.max_upload_bytes: int = int(os.getenv("MAX_UPLOAD_MB", "10")) * 1024 * 1024


settings = Settings()
