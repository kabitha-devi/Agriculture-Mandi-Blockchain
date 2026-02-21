from sqlalchemy import Column, Integer, String, Enum, DateTime, Float, Boolean, ForeignKey
from sqlalchemy.sql import func
from sqlalchemy.orm import relationship
from .database import Base
import enum


# ─── Enums ────────────────────────────────────────────────────────────────────

class UserRole(str, enum.Enum):
    farmer = "farmer"
    agent = "agent"
    logistics = "logistics"
    admin = "admin"


# ─── PHASE 1: Users ───────────────────────────────────────────────────────────

class User(Base):
    __tablename__ = "users"

    id            = Column(Integer, primary_key=True, index=True)
    name          = Column(String(100), nullable=False)
    phone         = Column(String(15), unique=True, index=True, nullable=False)
    password_hash = Column(String(255), nullable=False)
    role          = Column(Enum(UserRole), nullable=False)
    location      = Column(String(200), nullable=True)
    latitude      = Column(Float, nullable=True)
    longitude     = Column(Float, nullable=True)
    created_at    = Column(DateTime(timezone=True), server_default=func.now())

    # Relationships
    crop_lots      = relationship("CropLot", back_populates="farmer",
                                  foreign_keys="CropLot.farmer_id")
    mandi_bids     = relationship("MandiBid", back_populates="agent",
                                  foreign_keys="MandiBid.agent_id")
    logistics_bids = relationship("LogisticsBid", back_populates="provider",
                                  foreign_keys="LogisticsBid.provider_id")


# ─── PHASE 2: Crop Lots ───────────────────────────────────────────────────────

class CropLot(Base):
    __tablename__ = "crop_lots"

    id                = Column(Integer, primary_key=True, index=True)
    farmer_id         = Column(Integer, ForeignKey("users.id"), nullable=False)
    crop_type         = Column(String(100), nullable=False)
    quantity          = Column(Float, nullable=False)
    quality_grade     = Column(String(50))
    location          = Column(String(100))
    storage_available = Column(Boolean, default=False)
    created_at        = Column(DateTime(timezone=True), server_default=func.now())

    farmer       = relationship("User", back_populates="crop_lots",
                                foreign_keys=[farmer_id])
    mandi_bids   = relationship("MandiBid", back_populates="lot")
    logistics_bids = relationship("LogisticsBid", back_populates="lot")
    transactions = relationship("Transaction", back_populates="lot")


# ─── PHASE 3: Mandi Prices ─────────────────────────────────────────────────

class MandiPrice(Base):
    __tablename__ = "mandi_prices"

    id                = Column(Integer, primary_key=True, index=True)
    mandi_name        = Column(String(100), nullable=False)
    crop_type         = Column(String(100), nullable=False)
    price             = Column(Float, nullable=False)
    commission_percent = Column(Float, default=0.0)
    handling_fee      = Column(Float, default=0.0)
    distance_km       = Column(Float, default=0.0)


# ─── PHASE 5: Mandi Bids ───────────────────────────────────────────────────

class MandiBid(Base):
    __tablename__ = "mandi_bids"

    id                 = Column(Integer, primary_key=True, index=True)
    lot_id             = Column(Integer, ForeignKey("crop_lots.id"), nullable=False)
    agent_id           = Column(Integer, ForeignKey("users.id"), nullable=False)
    commission_percent = Column(Float, nullable=False)
    handling_fee       = Column(Float, nullable=False)
    created_at         = Column(DateTime(timezone=True), server_default=func.now())

    lot   = relationship("CropLot", back_populates="mandi_bids")
    agent = relationship("User", back_populates="mandi_bids",
                         foreign_keys=[agent_id])


# ─── PHASE 6: Logistics Bids ───────────────────────────────────────────────

class LogisticsBid(Base):
    __tablename__ = "logistics_bids"

    id             = Column(Integer, primary_key=True, index=True)
    lot_id         = Column(Integer, ForeignKey("crop_lots.id"), nullable=False)
    provider_id    = Column(Integer, ForeignKey("users.id"), nullable=False)
    cost_per_km    = Column(Float, nullable=False)
    estimated_time = Column(Integer, nullable=False)   # hours
    created_at     = Column(DateTime(timezone=True), server_default=func.now())

    lot      = relationship("CropLot", back_populates="logistics_bids")
    provider = relationship("User", back_populates="logistics_bids",
                            foreign_keys=[provider_id])


# ─── PHASE 7: Transactions ─────────────────────────────────────────────────

class Transaction(Base):
    __tablename__ = "transactions"

    id                  = Column(Integer, primary_key=True, index=True)
    lot_id              = Column(Integer, ForeignKey("crop_lots.id"), nullable=False)
    selected_mandi      = Column(Integer, ForeignKey("mandi_bids.id"), nullable=True)
    selected_logistics  = Column(Integer, ForeignKey("logistics_bids.id"), nullable=True)
    final_profit        = Column(Float, nullable=True)
    status              = Column(String(50), default="pending")
    created_at          = Column(DateTime(timezone=True), server_default=func.now())

    lot = relationship("CropLot", back_populates="transactions")
