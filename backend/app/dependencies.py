from fastapi import Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer
from sqlalchemy.orm import Session
from jose import JWTError

from . import models, auth
from .database import SessionLocal

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/auth/login")


# ─── DB Dependency ────────────────────────────────────────────────────────────

def get_db():
    """Provide a SQLAlchemy session per request and ensure cleanup."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


# ─── Current User ─────────────────────────────────────────────────────────────

def get_current_user(
    token: str = Depends(oauth2_scheme),
    db:    Session = Depends(get_db)
) -> models.User:
    """Extract and validate the current user from the JWT token."""
    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Could not validate credentials",
        headers={"WWW-Authenticate": "Bearer"},
    )
    try:
        payload = auth.decode_token(token)
        phone: str = payload.get("sub")
        if phone is None:
            raise credentials_exception
    except JWTError:
        raise credentials_exception

    user = db.query(models.User).filter(models.User.phone == phone).first()
    if user is None:
        raise credentials_exception
    return user


# ─── Role Guards ──────────────────────────────────────────────────────────────

def require_role(*roles: str):
    """Factory that returns a dependency enforcing the given role(s)."""
    def role_checker(current_user: models.User = Depends(get_current_user)):
        if current_user.role.value not in roles:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=f"Access denied. Required role(s): {', '.join(roles)}"
            )
        return current_user
    return role_checker


# ─── Convenience Role Dependencies ────────────────────────────────────────────

def farmer_only(current_user: models.User = Depends(require_role("farmer"))):
    return current_user

def agent_only(current_user: models.User = Depends(require_role("agent"))):
    return current_user

def logistics_only(current_user: models.User = Depends(require_role("logistics"))):
    return current_user

def admin_only(current_user: models.User = Depends(require_role("admin"))):
    return current_user
