"""
Phase 3 + 4 — Mandi Price & Net Profit Optimization Routes

GET /optimize/{lot_id}
  → For each mandi that sells this crop type, compute:
      transport_cost = distance_km × 8 × quantity
      commission     = price × quantity × commission_percent / 100
      net_profit     = (price × quantity) - (transport_cost + commission + handling_fee)
  → Return sorted list, best option flagged.

Also includes a seed endpoint to load mock mandi price data for testing.
"""

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List

from .. import models, schemas
from ..dependencies import get_db, get_current_user, admin_only

router = APIRouter()


# ── Seed Mock Mandi Data (Admin only) ────────────────────────────────────────

MOCK_MANDI_DATA = [
    {"mandi_name": "Azadpur Mandi",    "crop_type": "Wheat",  "price": 2200.0, "commission_percent": 2.5, "handling_fee": 500.0,  "distance_km": 40.0},
    {"mandi_name": "Ghazipur Mandi",   "crop_type": "Wheat",  "price": 2150.0, "commission_percent": 2.0, "handling_fee": 400.0,  "distance_km": 25.0},
    {"mandi_name": "Najafgarh Mandi",  "crop_type": "Wheat",  "price": 2300.0, "commission_percent": 3.0, "handling_fee": 600.0,  "distance_km": 60.0},
    {"mandi_name": "Azadpur Mandi",    "crop_type": "Rice",   "price": 3500.0, "commission_percent": 2.5, "handling_fee": 500.0,  "distance_km": 40.0},
    {"mandi_name": "Ghazipur Mandi",   "crop_type": "Rice",   "price": 3400.0, "commission_percent": 2.0, "handling_fee": 400.0,  "distance_km": 25.0},
    {"mandi_name": "Okhla Mandi",      "crop_type": "Rice",   "price": 3600.0, "commission_percent": 3.5, "handling_fee": 700.0,  "distance_km": 55.0},
    {"mandi_name": "Azadpur Mandi",    "crop_type": "Cotton", "price": 6000.0, "commission_percent": 2.5, "handling_fee": 800.0,  "distance_km": 40.0},
    {"mandi_name": "Faridabad Mandi",  "crop_type": "Cotton", "price": 6200.0, "commission_percent": 3.0, "handling_fee": 1000.0, "distance_km": 35.0},
    {"mandi_name": "Panipat Mandi",    "crop_type": "Cotton", "price": 6100.0, "commission_percent": 2.0, "handling_fee": 700.0,  "distance_km": 90.0},
    {"mandi_name": "Azadpur Mandi",    "crop_type": "Onion",  "price": 1800.0, "commission_percent": 2.0, "handling_fee": 300.0,  "distance_km": 40.0},
    {"mandi_name": "Ghazipur Mandi",   "crop_type": "Onion",  "price": 1750.0, "commission_percent": 1.5, "handling_fee": 250.0,  "distance_km": 25.0},
    {"mandi_name": "Najafgarh Mandi",  "crop_type": "Onion",  "price": 1900.0, "commission_percent": 2.5, "handling_fee": 400.0,  "distance_km": 60.0},
]

@router.post("/seed-mandi-data", summary="Seed mock mandi price data (Admin)")
def seed_mandi_data(
    db: Session = Depends(get_db),
    current_user: models.User = Depends(admin_only)
):
    """Populates the mandi_prices table with realistic mock data for testing."""
    existing = db.query(models.MandiPrice).count()
    if existing > 0:
        return {"message": f"Already seeded. {existing} records exist. Delete them first to re-seed."}

    for row in MOCK_MANDI_DATA:
        db.add(models.MandiPrice(**row))
    db.commit()

    return {"message": f"Seeded {len(MOCK_MANDI_DATA)} mandi price records successfully."}


# ── Get all mandi prices ──────────────────────────────────────────────────────

@router.get(
    "/mandi-prices",
    summary="Get all mandi prices (open endpoint)"
)
def get_mandi_prices(
    crop_type: str = None,
    db: Session = Depends(get_db)
):
    """Returns mandi price data. Optionally filter by crop_type."""
    query = db.query(models.MandiPrice)
    if crop_type:
        query = query.filter(models.MandiPrice.crop_type.ilike(f"%{crop_type}%"))
    return query.all()


# ── Net Profit Optimization Engine ───────────────────────────────────────────

@router.get(
    "/{lot_id}",
    response_model=List[schemas.OptimizationResult],
    summary="Get ranked mandi options for a crop lot"
)
def optimize_lot(
    lot_id: int,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(get_current_user)
):
    """
    **Phase 4 — Net Profit Optimization Engine**

    For a given crop lot, calculates net profit at every matching mandi:

    ```
    transport_cost = distance_km × ₹8/km × quantity
    commission      = price × quantity × commission_percent / 100
    gross_revenue   = price × quantity
    net_profit      = gross_revenue − (transport_cost + commission + handling_fee)
    ```

    Returns a list sorted by **net_profit descending**,
    with `is_best: true` flagged on the highest-profit option.
    """
    lot = db.query(models.CropLot).filter(models.CropLot.id == lot_id).first()
    if not lot:
        raise HTTPException(status_code=404, detail="Crop lot not found")

    mandis = db.query(models.MandiPrice).filter(
        models.MandiPrice.crop_type.ilike(lot.crop_type)
    ).all()

    if not mandis:
        raise HTTPException(
            status_code=404,
            detail=f"No mandi price data found for crop type '{lot.crop_type}'. "
                   f"Please seed mandi data first via POST /optimize/seed-mandi-data"
        )

    results = []
    TRANSPORT_RATE_PER_KM = 8.0   # ₹ per km per quintal

    for m in mandis:
        transport_cost = m.distance_km * TRANSPORT_RATE_PER_KM * lot.quantity
        commission     = m.price * lot.quantity * m.commission_percent / 100
        gross_revenue  = m.price * lot.quantity
        net_profit     = gross_revenue - (transport_cost + commission + m.handling_fee)

        results.append(schemas.OptimizationResult(
            mandi_name     = m.mandi_name,
            price_per_unit = m.price,
            distance_km    = m.distance_km,
            transport_cost = round(transport_cost, 2),
            commission     = round(commission, 2),
            handling_fee   = m.handling_fee,
            gross_revenue  = round(gross_revenue, 2),
            net_profit     = round(net_profit, 2),
        ))

    # Sort by net profit descending
    results.sort(key=lambda r: r.net_profit, reverse=True)

    # Flag the best option
    if results:
        results[0].is_best = True

    return results
