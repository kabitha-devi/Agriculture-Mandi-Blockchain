"""
Phase 7 — Transaction Routes
Farmer can:
  - View best combined offer (mandi + logistics)
  - Accept and finalize transaction
  - View transaction history
"""

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List, Optional

from .. import models, schemas
from ..dependencies import get_db, farmer_only, get_current_user

router = APIRouter()


# ── Get best combined offer for a lot ─────────────────────────────────────────

@router.get(
    "/best-offer/{lot_id}",
    summary="Get best combined mandi + logistics offer"
)
def get_best_offer(
    lot_id: int,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(farmer_only)
):
    """
    Returns the best combined offer:
    - Best mandi bid (lowest commission + handling fee)
    - Best logistics bid (lowest transport cost)
    - Final net profit calculation
    """
    # Verify lot ownership
    lot = db.query(models.CropLot).filter(
        models.CropLot.id == lot_id,
        models.CropLot.farmer_id == current_user.id
    ).first()
    if not lot:
        raise HTTPException(status_code=404, detail="Crop lot not found")

    # Get all mandi bids
    mandi_bids = db.query(models.MandiBid).filter(
        models.MandiBid.lot_id == lot_id
    ).all()
    if not mandi_bids:
        raise HTTPException(status_code=404, detail="No mandi bids available")

    # Get all logistics bids
    logistics_bids = db.query(models.LogisticsBid).filter(
        models.LogisticsBid.lot_id == lot_id
    ).all()
    if not logistics_bids:
        raise HTTPException(status_code=404, detail="No logistics bids available")

    # Get mandi price for this crop
    mandi_price = db.query(models.MandiPrice).filter(
        models.MandiPrice.crop_type == lot.crop_type
    ).first()
    if not mandi_price:
        raise HTTPException(status_code=404, detail="No mandi price data available")

    # Calculate best mandi bid
    best_mandi = None
    min_mandi_cost = float('inf')
    
    for bid in mandi_bids:
        commission = (mandi_price.price * lot.quantity * bid.commission_percent) / 100
        total_mandi_cost = commission + bid.handling_fee
        
        if total_mandi_cost < min_mandi_cost:
            min_mandi_cost = total_mandi_cost
            best_mandi = {
                "bid_id": bid.id,
                "agent_id": bid.agent_id,
                "commission_percent": bid.commission_percent,
                "handling_fee": bid.handling_fee,
                "total_cost": total_mandi_cost
            }

    # Calculate best logistics bid
    best_logistics = None
    min_logistics_cost = float('inf')
    
    for bid in logistics_bids:
        transport_cost = bid.cost_per_km * mandi_price.distance_km * lot.quantity
        
        if transport_cost < min_logistics_cost:
            min_logistics_cost = transport_cost
            best_logistics = {
                "bid_id": bid.id,
                "provider_id": bid.provider_id,
                "cost_per_km": bid.cost_per_km,
                "estimated_time": bid.estimated_time,
                "total_cost": transport_cost
            }

    # Calculate final profit
    gross_revenue = mandi_price.price * lot.quantity
    total_costs = min_mandi_cost + min_logistics_cost
    final_profit = gross_revenue - total_costs

    return {
        "lot_id": lot_id,
        "crop_type": lot.crop_type,
        "quantity": lot.quantity,
        "mandi_price": mandi_price.price,
        "gross_revenue": gross_revenue,
        "best_mandi_bid": best_mandi,
        "best_logistics_bid": best_logistics,
        "total_costs": total_costs,
        "final_profit": final_profit
    }


# ── Accept and finalize transaction ───────────────────────────────────────────

@router.post(
    "/accept/{lot_id}",
    response_model=schemas.TransactionResponse,
    summary="Accept best offer and create transaction"
)
def accept_transaction(
    lot_id: int,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(farmer_only)
):
    """
    Farmer accepts the best combined offer.
    Creates a transaction record with:
    - Selected mandi bid
    - Selected logistics bid
    - Final profit
    - Status: 'accepted'
    """
    # Get best offer first
    best_offer = get_best_offer(lot_id, db, current_user)

    # Check if transaction already exists
    existing = db.query(models.Transaction).filter(
        models.Transaction.lot_id == lot_id
    ).first()
    if existing:
        raise HTTPException(
            status_code=400,
            detail="Transaction already exists for this lot"
        )

    # Create transaction
    transaction = models.Transaction(
        lot_id=lot_id,
        selected_mandi=best_offer["best_mandi_bid"]["bid_id"],
        selected_logistics=best_offer["best_logistics_bid"]["bid_id"],
        final_profit=best_offer["final_profit"],
        status="accepted"
    )
    
    db.add(transaction)
    db.commit()
    db.refresh(transaction)
    
    return transaction


# ── Get transaction history ───────────────────────────────────────────────────

@router.get(
    "/history",
    response_model=List[schemas.TransactionResponse],
    summary="Get all transactions for current farmer"
)
def get_transaction_history(
    db: Session = Depends(get_db),
    current_user: models.User = Depends(farmer_only)
):
    """Returns all transactions for the logged-in farmer."""
    transactions = db.query(models.Transaction).join(
        models.CropLot
    ).filter(
        models.CropLot.farmer_id == current_user.id
    ).all()
    
    return transactions


# ── Get specific transaction details ──────────────────────────────────────────

@router.get(
    "/{transaction_id}",
    response_model=schemas.TransactionResponse,
    summary="Get transaction details"
)
def get_transaction(
    transaction_id: int,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(farmer_only)
):
    """Returns details of a specific transaction."""
    transaction = db.query(models.Transaction).join(
        models.CropLot
    ).filter(
        models.Transaction.id == transaction_id,
        models.CropLot.farmer_id == current_user.id
    ).first()
    
    if not transaction:
        raise HTTPException(status_code=404, detail="Transaction not found")
    
    return transaction


# ── Update transaction status (optional) ──────────────────────────────────────

@router.patch(
    "/{transaction_id}/status",
    summary="Update transaction status"
)
def update_transaction_status(
    transaction_id: int,
    status: str,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(farmer_only)
):
    """
    Update transaction status.
    Valid statuses: pending, accepted, in_transit, completed, cancelled
    """
    valid_statuses = ["pending", "accepted", "in_transit", "completed", "cancelled"]
    if status not in valid_statuses:
        raise HTTPException(
            status_code=400,
            detail=f"Invalid status. Must be one of: {', '.join(valid_statuses)}"
        )

    transaction = db.query(models.Transaction).join(
        models.CropLot
    ).filter(
        models.Transaction.id == transaction_id,
        models.CropLot.farmer_id == current_user.id
    ).first()
    
    if not transaction:
        raise HTTPException(status_code=404, detail="Transaction not found")
    
    transaction.status = status
    db.commit()
    
    return {"message": f"Transaction status updated to {status}"}
