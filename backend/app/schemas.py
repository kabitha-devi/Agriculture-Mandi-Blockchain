from pydantic import BaseModel, field_validator
from enum import Enum
from typing import Optional
from datetime import datetime


# ─── Shared Enums ─────────────────────────────────────────────────────────────

class UserRole(str, Enum):
    farmer    = "farmer"
    agent     = "agent"
    logistics = "logistics"
    admin     = "admin"


# ─── Auth Schemas ─────────────────────────────────────────────────────────────

class UserCreate(BaseModel):
    name:     str
    phone:    str
    password: str
    role:     UserRole
    location: Optional[str] = None
    latitude: Optional[float] = None
    longitude: Optional[float] = None

    @field_validator("phone")
    @classmethod
    def phone_must_be_numeric(cls, v):
        if not v.replace("+", "").replace("-", "").isdigit():
            raise ValueError("Phone must contain only digits")
        if len(v) < 10:
            raise ValueError("Phone must be at least 10 digits")
        return v

    @field_validator("password")
    @classmethod
    def password_min_length(cls, v):
        if len(v) < 6:
            raise ValueError("Password must be at least 6 characters")
        return v


class UserLogin(BaseModel):
    phone:    str
    password: str


class Token(BaseModel):
    access_token: str
    token_type:   str


class TokenData(BaseModel):
    phone: Optional[str] = None
    role:  Optional[str] = None


class UserResponse(BaseModel):
    id:         int
    name:       str
    phone:      str
    role:       UserRole
    created_at: datetime

    class Config:
        from_attributes = True


# ─── Crop Lot Schemas (Phase 2) ───────────────────────────────────────────────

class CropLotCreate(BaseModel):
    crop_type:         str
    quantity:          float
    quality_grade:     Optional[str] = None
    location:          Optional[str] = None
    storage_available: bool = False


class CropLotResponse(BaseModel):
    id:                int
    farmer_id:         int
    crop_type:         str
    quantity:          float
    quality_grade:     Optional[str]
    location:          Optional[str]
    storage_available: bool
    created_at:        datetime

    class Config:
        from_attributes = True


# ─── Mandi Bid Schemas (Phase 5) ─────────────────────────────────────────────

class MandiBidCreate(BaseModel):
    lot_id:             int
    commission_percent: float
    handling_fee:       float


class MandiBidResponse(BaseModel):
    id:                 int
    lot_id:             int
    agent_id:           int
    commission_percent: float
    handling_fee:       float
    created_at:         datetime

    class Config:
        from_attributes = True


# ─── Logistics Bid Schemas (Phase 6) ─────────────────────────────────────────

class LogisticsBidCreate(BaseModel):
    lot_id:         int
    cost_per_km:    float
    estimated_time: int


class LogisticsBidResponse(BaseModel):
    id:             int
    lot_id:         int
    provider_id:    int
    cost_per_km:    float
    estimated_time: int
    created_at:     datetime

    class Config:
        from_attributes = True


# ─── Optimization Response (Phase 4) ─────────────────────────────────────────

class OptimizationResult(BaseModel):
    mandi_name:        str
    price_per_unit:    float
    distance_km:       float
    transport_cost:    float
    commission:        float
    handling_fee:      float
    gross_revenue:     float
    net_profit:        float
    is_best:           bool = False


# ─── Transaction Schemas (Phase 7) ───────────────────────────────────────────

class TransactionCreate(BaseModel):
    lot_id:             int
    selected_mandi:     Optional[int] = None
    selected_logistics: Optional[int] = None

class TransactionResponse(BaseModel):
    id:                 int
    lot_id:             int
    selected_mandi:     Optional[int]
    selected_logistics: Optional[int]
    final_profit:       float
    status:             str
    created_at:         datetime

    class Config:
        from_attributes = True
