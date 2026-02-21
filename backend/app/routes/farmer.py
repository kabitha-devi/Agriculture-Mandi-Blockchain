from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List

from .. import models, schemas
from ..dependencies import get_db, farmer_only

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
