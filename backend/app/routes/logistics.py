"""
Phase 6 — Logistics Routes
Logistics providers can:
  - View all crop lots
  - Submit a logistics bid (cost per km + estimated delivery time)
  - View all logistics bids for a lot
"""

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List

from .. import models, schemas
from ..dependencies import get_db, logistics_only

router = APIRouter()


# ── View all crop lots ────────────────────────────────────────────────────────

@router.get(
    "/lots",
    response_model=List[schemas.CropLotResponse],
    summary="View all crop lots (Logistics Provider)"
)
def get_lots(
    db: Session = Depends(get_db),
    current_user: models.User = Depends(logistics_only)
):
    """Returns all crop lots that need logistics."""
    return db.query(models.CropLot).all()


# ── Submit a logistics bid ────────────────────────────────────────────────────

@router.post(
    "/bid",
    response_model=schemas.LogisticsBidResponse,
    summary="Submit a logistics bid"
)
def submit_logistics_bid(
    bid: schemas.LogisticsBidCreate,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(logistics_only)
):
    """
    Logistics provider submits a bid:
    - **lot_id**: Which crop lot to transport
    - **cost_per_km**: Rate per km (₹)
    - **estimated_time**: Estimated delivery time in hours
    """
    lot = db.query(models.CropLot).filter(models.CropLot.id == bid.lot_id).first()
    if not lot:
        raise HTTPException(status_code=404, detail="Crop lot not found")

    # Prevent duplicate bids from same provider on same lot
    existing = db.query(models.LogisticsBid).filter(
        models.LogisticsBid.lot_id      == bid.lot_id,
        models.LogisticsBid.provider_id == current_user.id
    ).first()
    if existing:
        raise HTTPException(
            status_code=400,
            detail="You have already submitted a logistics bid for this lot."
        )

    new_bid = models.LogisticsBid(
        lot_id         = bid.lot_id,
        provider_id    = current_user.id,
        cost_per_km    = bid.cost_per_km,
        estimated_time = bid.estimated_time
    )
    db.add(new_bid)
    db.commit()
    db.refresh(new_bid)
    return new_bid


# ── View all logistics bids for a lot ────────────────────────────────────────

@router.get(
    "/bids/{lot_id}",
    response_model=List[schemas.LogisticsBidResponse],
    summary="Get all logistics bids for a lot"
)
def get_logistics_bids(
    lot_id: int,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(logistics_only)
):
    """Returns all logistics bids submitted for a specific crop lot."""
    lot = db.query(models.CropLot).filter(models.CropLot.id == lot_id).first()
    if not lot:
        raise HTTPException(status_code=404, detail="Crop lot not found")

    return db.query(models.LogisticsBid).filter(
        models.LogisticsBid.lot_id == lot_id
    ).all()
