"""Pydantic models (request/response schemas)."""
from datetime import datetime
from enum import Enum
from typing import Optional

from pydantic import BaseModel, ConfigDict, EmailStr, Field, model_validator


# ---------------------------------------------------------------- enums
class Category(str, Enum):
    oil = "oil"
    acrylic = "acrylic"
    watercolor = "watercolor"
    mixed_media = "mixed_media"


class PaintingStatus(str, Enum):
    available = "available"
    sold = "sold"


class PaymentMethod(str, Enum):
    cod = "cod"
    upi = "upi"
    razorpay = "razorpay"


class PaymentStatus(str, Enum):
    pending = "pending"
    paid = "paid"


class OrderStatus(str, Enum):
    pending = "pending"
    shipped = "shipped"
    delivered = "delivered"
    cancelled = "cancelled"


class CommissionStatus(str, Enum):
    new = "new"
    in_progress = "in_progress"
    completed = "completed"


class _Out(BaseModel):
    model_config = ConfigDict(populate_by_name=True)


# ---------------------------------------------------------------- auth
class LoginRequest(BaseModel):
    username: str = Field(min_length=1, max_length=100)
    password: str = Field(min_length=1, max_length=200)


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    expires_in: int  # seconds


class AdminMe(BaseModel):
    username: str


# ---------------------------------------------------------------- paintings
class PaintingBase(BaseModel):
    title: str = Field(min_length=1, max_length=120)
    category: Category
    dimensions: str = Field(min_length=1, max_length=60, examples=["24 x 36 inches"])
    price: int = Field(gt=0, le=100_000_000, description="Price in INR (whole rupees)")
    image_url: str = Field(min_length=1, max_length=500)
    description: str = Field(default="", max_length=5000)
    year: Optional[int] = Field(default=None, ge=1900, le=2100)


class PaintingCreate(PaintingBase):
    status: PaintingStatus = PaintingStatus.available


class PaintingUpdate(BaseModel):
    title: Optional[str] = Field(default=None, min_length=1, max_length=120)
    category: Optional[Category] = None
    dimensions: Optional[str] = Field(default=None, min_length=1, max_length=60)
    price: Optional[int] = Field(default=None, gt=0, le=100_000_000)
    image_url: Optional[str] = Field(default=None, min_length=1, max_length=500)
    description: Optional[str] = Field(default=None, max_length=5000)
    year: Optional[int] = Field(default=None, ge=1900, le=2100)
    status: Optional[PaintingStatus] = None


class PaintingStatusUpdate(BaseModel):
    status: PaintingStatus


class PaintingOut(PaintingBase, _Out):
    id: str
    status: PaintingStatus
    created_at: datetime
    updated_at: datetime


# ---------------------------------------------------------------- orders
PHONE_PATTERN = r"^\+?[0-9][0-9\s-]{8,16}[0-9]$"


class ShippingAddress(BaseModel):
    line1: str = Field(min_length=3, max_length=200)
    line2: Optional[str] = Field(default=None, max_length=200)
    city: str = Field(min_length=2, max_length=80)
    state: str = Field(min_length=2, max_length=80)
    pincode: str = Field(pattern=r"^[1-9][0-9]{5}$")
    country: str = Field(default="India", max_length=60)


class OrderCreate(BaseModel):
    buyer_name: str = Field(min_length=2, max_length=100)
    phone: str = Field(pattern=PHONE_PATTERN)
    email: EmailStr
    shipping_address: ShippingAddress
    painting_ids: list[str] = Field(min_length=1, max_length=20)
    payment_method: PaymentMethod
    # Reference returned by the (mock) payment screen for UPI / Razorpay.
    payment_reference: Optional[str] = Field(default=None, max_length=100)
    notes: Optional[str] = Field(default=None, max_length=1000)


class OrderItem(BaseModel):
    painting_id: str
    title: str
    price: int
    image_url: str
    dimensions: str
    category: Category


class OrderStatusUpdate(BaseModel):
    status: OrderStatus


class OrderOut(_Out):
    id: str
    buyer_name: str
    phone: str
    email: str
    shipping_address: ShippingAddress
    items: list[OrderItem]
    total: int
    payment_method: PaymentMethod
    payment_status: PaymentStatus
    payment_reference: Optional[str] = None
    notes: Optional[str] = None
    status: OrderStatus
    created_at: datetime
    updated_at: datetime


# ---------------------------------------------------------------- commissions
class CommissionCreate(BaseModel):
    name: str = Field(min_length=2, max_length=100)
    email: Optional[EmailStr] = None
    whatsapp: Optional[str] = Field(default=None, pattern=PHONE_PATTERN)
    size: str = Field(min_length=1, max_length=80)
    medium: str = Field(min_length=1, max_length=60)
    budget_range: str = Field(min_length=1, max_length=60)
    description: str = Field(min_length=10, max_length=3000)
    reference_image_url: Optional[str] = Field(default=None, max_length=500)

    @model_validator(mode="after")
    def _needs_contact(self) -> "CommissionCreate":
        if not self.email and not self.whatsapp:
            raise ValueError("Please provide an email or a WhatsApp number")
        return self


class CommissionStatusUpdate(BaseModel):
    status: CommissionStatus


class CommissionOut(_Out):
    id: str
    name: str
    email: Optional[str] = None
    whatsapp: Optional[str] = None
    size: str
    medium: str
    budget_range: str
    description: str
    reference_image_url: Optional[str] = None
    status: CommissionStatus
    created_at: datetime
    updated_at: datetime


# ---------------------------------------------------------------- misc
class UploadResponse(BaseModel):
    url: str  # path relative to the server, e.g. /uploads/paintings/abc.jpg


class DashboardStats(BaseModel):
    total_paintings: int
    available_paintings: int
    sold_paintings: int
    total_orders: int
    pending_orders: int
    pending_commissions: int
    new_commissions: int
    revenue: int
