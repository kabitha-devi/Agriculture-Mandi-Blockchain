from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .database import Base, engine
from .routes import auth_routes, farmer, agent, logistics, optimization, transaction

# ── Create all tables at startup ─────────────────────────────────────────────
Base.metadata.create_all(bind=engine)

# ── App instance ─────────────────────────────────────────────────────────────
app = FastAPI(
    title="FPIS — Farmer Price Intelligence System",
    description=(
        "Full backend for FPIS: Authentication, Crop Lots, Mandi Prices, "
        "Net Profit Optimization, Reverse Bidding, and Logistics Management."
    ),
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
)

# ── CORS (allow Flutter / any frontend on localhost) ─────────────────────────
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],          # restrict in production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Routers ───────────────────────────────────────────────────────────────────
app.include_router(auth_routes.router, prefix="/auth",         tags=["Auth"])
app.include_router(farmer.router,      prefix="/farmer",       tags=["Farmer"])
app.include_router(agent.router,       prefix="/agent",        tags=["Agent / Mandi"])
app.include_router(logistics.router,   prefix="/logistics",    tags=["Logistics"])
app.include_router(optimization.router,prefix="/optimize",     tags=["Optimization"])
app.include_router(transaction.router, prefix="/transaction",  tags=["Transaction"])


@app.get("/", tags=["Health"])
def health_check():
    return {"status": "ok", "message": "FPIS API is running 🚀"}
