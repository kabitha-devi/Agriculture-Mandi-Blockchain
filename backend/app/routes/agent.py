"""
Phase 5 — Agent (Mandi) Routes
Agents can:
  - View all open crop lots
  - Submit a bid (commission + handling fee) on a lot
  - View all bids for a lot (to know competition)
"""

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List

from .. import models, schemas
from ..dependencies import get_db, agent_only, get_current_user

router = APIRouter()


# ── View all open crop lots ───────────────────────────────────────────────────

@router.get(
    "/lots",
    response_model=List[schemas.CropLotResponse],
    summary="View all open crop lots (Agent)"
)
def get_open_lots(
    db: Session = Depends(get_db),
    current_user: models.User = Depends(agent_only)
):
    """Returns all crop lots available for bidding."""
    return db.query(models.CropLot).all()


# ── Submit a bid on a lot ─────────────────────────────────────────────────────

@router.post(
    "/bid",
    response_model=schemas.MandiBidResponse,
    summary="Submit a mandi bid on a crop lot"
)
def submit_bid(
    bid: schemas.MandiBidCreate,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(agent_only)
):
    """
    Agent submits a bid specifying:
    - **lot_id**: Which crop lot to bid on
    - **commission_percent**: Commission percentage offered
    - **handling_fee**: Fixed handling fee (₹)

    Lower total cost = more competitive bid.
    """
    lot = db.query(models.CropLot).filter(models.CropLot.id == bid.lot_id).first()
    if not lot:
        raise HTTPException(status_code=404, detail="Crop lot not found")

    # Prevent duplicate bids from same agent on same lot
    existing = db.query(models.MandiBid).filter(
        models.MandiBid.lot_id   == bid.lot_id,
        models.MandiBid.agent_id == current_user.id
    ).first()
    if existing:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="You have already submitted a bid on this lot. Use update instead."
        )

    new_bid = models.MandiBid(
        lot_id             = bid.lot_id,
        agent_id           = current_user.id,
        commission_percent = bid.commission_percent,
        handling_fee       = bid.handling_fee
    )
    db.add(new_bid)
    db.commit()
    db.refresh(new_bid)
    return new_bid


# ── View all bids for a specific lot ─────────────────────────────────────────

@router.get(
    "/bids/{lot_id}",
    response_model=List[schemas.MandiBidResponse],
    summary="Get all mandi bids for a lot"
)
def get_bids_for_lot(
    lot_id: int,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(agent_only)
):
    """Returns all mandi bids submitted for a specific crop lot."""
    lot = db.query(models.CropLot).filter(models.CropLot.id == lot_id).first()
    if not lot:
        raise HTTPException(status_code=404, detail="Crop lot not found")

    bids = db.query(models.MandiBid).filter(
        models.MandiBid.lot_id == lot_id
    ).all()
    return bids
