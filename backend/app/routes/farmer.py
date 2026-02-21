from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List

from .. import models, schemas
from ..dependencies import get_db, farmer_only, get_current_user

router = APIRouter()


@router.post(
    "/lots",
    response_model=schemas.CropLotResponse,
    summary="Create a new crop lot"
)
def create_crop_lot(
    lot:          schemas.CropLotCreate,
    db:           Session = Depends(get_db),
    current_user: models.User = Depends(farmer_only)
):
    """
    Farmer creates a new crop lot for sale.

    Fields:
    - **crop_type**: e.g. Wheat, Rice, Cotton
    - **quantity**: in quintals
    - **quality_grade**: A, B, C etc.
    - **location**: City / Village name
    - **storage_available**: Is cold storage available?
    """
    new_lot = models.CropLot(
        farmer_id         = current_user.id,
        crop_type         = lot.crop_type,
        quantity          = lot.quantity,
        quality_grade     = lot.quality_grade,
        location          = lot.location,
        storage_available = lot.storage_available
    )
    db.add(new_lot)
    db.commit()
    db.refresh(new_lot)
    return new_lot


@router.get(
    "/lots",
    response_model=List[schemas.CropLotResponse],
    summary="Get all lots for current farmer"
)
def get_my_lots(
    db:           Session = Depends(get_db),
    current_user: models.User = Depends(farmer_only)
):
    """Returns all crop lots created by the logged-in farmer."""
    return db.query(models.CropLot).filter(
        models.CropLot.farmer_id == current_user.id
    ).all()


@router.get(
    "/lots/{lot_id}",
    response_model=schemas.CropLotResponse,
    summary="Get a specific crop lot"
)
def get_lot(
    lot_id:       int,
    db:           Session = Depends(get_db),
    current_user: models.User = Depends(farmer_only)
):
    """Returns a specific crop lot owned by the current farmer."""
    lot = db.query(models.CropLot).filter(
        models.CropLot.id        == lot_id,
        models.CropLot.farmer_id == current_user.id
    ).first()
    if not lot:
        raise HTTPException(status_code=404, detail="Crop lot not found")
    return lot


@router.get(
    "/lots/{lot_id}/bids",
    summary="Get all bids for farmer's lot"
)
def get_lot_bids(
    lot_id: int,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(farmer_only)
):
    """Returns all mandi and logistics bids for a specific lot."""
    lot = db.query(models.CropLot).filter(
        models.CropLot.id == lot_id,
        models.CropLot.farmer_id == current_user.id
    ).first()
    if not lot:
        raise HTTPException(status_code=404, detail="Crop lot not found")
    
    mandi_bids = db.query(models.MandiBid).filter(
        models.MandiBid.lot_id == lot_id
    ).all()
    
    logistics_bids = db.query(models.LogisticsBid).filter(
        models.LogisticsBid.lot_id == lot_id
    ).all()
    
    return {
        "lot_id": lot_id,
        "mandi_bids": [{
            "id": b.id,
            "agent_id": b.agent_id,
            "commission_percent": b.commission_percent,
            "handling_fee": b.handling_fee,
            "created_at": b.created_at
        } for b in mandi_bids],
        "logistics_bids": [{
            "id": b.id,
            "provider_id": b.provider_id,
            "cost_per_km": b.cost_per_km,
            "estimated_time": b.estimated_time,
            "created_at": b.created_at
        } for b in logistics_bids],
        "total_bids": len(mandi_bids) + len(logistics_bids)
    }
