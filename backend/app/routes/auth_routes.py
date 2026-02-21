from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from .. import models, schemas, auth
from ..dependencies import get_db, get_current_user

router = APIRouter()


@router.post("/register", summary="Register a new user")
def register(user: schemas.UserCreate, db: Session = Depends(get_db)):
    """
    Register a new user with role: farmer | agent | logistics | admin

    - **name**: Full name
    - **phone**: Unique phone number (used as login ID)
    - **password**: Min 6 characters
    - **role**: One of farmer | agent | logistics | admin
    """
    existing = db.query(models.User).filter(
        models.User.phone == user.phone
    ).first()

    if existing:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Phone number already registered"
        )

    new_user = models.User(
        name          = user.name,
        phone         = user.phone,
        password_hash = auth.hash_password(user.password),
        role          = user.role,
        location      = user.location,
        latitude      = user.latitude,
        longitude     = user.longitude
    )
    db.add(new_user)
    db.commit()
    db.refresh(new_user)

    return {
        "message": "User registered successfully",
        "user_id": new_user.id,
        "role":    new_user.role.value
    }


@router.post("/login", response_model=schemas.Token, summary="Login and get JWT")
def login(user: schemas.UserLogin, db: Session = Depends(get_db)):
    """
    Login with phone + password → returns a Bearer JWT token.

    Use the token in: `Authorization: Bearer <token>`
    """
    db_user = db.query(models.User).filter(
        models.User.phone == user.phone
    ).first()

    if not db_user or not auth.verify_password(user.password, db_user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid phone number or password",
            headers={"WWW-Authenticate": "Bearer"}
        )

    token = auth.create_access_token(
        data={"sub": db_user.phone, "role": db_user.role.value, "id": db_user.id}
    )

    return {"access_token": token, "token_type": "bearer"}


@router.get(
    "/profile",
    response_model=schemas.UserResponse,
    summary="Get current user profile"
)
def get_profile(current_user: models.User = Depends(get_current_user)):
    """Returns the profile of the currently authenticated user."""
    return current_user
