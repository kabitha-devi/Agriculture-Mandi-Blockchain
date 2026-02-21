# FPIS - Farmer Price Intelligence System 🌾

[![Flutter](https://img.shields.io/badge/Flutter-3.9.2-blue.svg)](https://flutter.dev/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.129.0-green.svg)](https://fastapi.tiangolo.com/)
[![MySQL](https://img.shields.io/badge/MySQL-8.0-orange.svg)](https://www.mysql.com/)

## 🎯 Overview

FPIS is a comprehensive agricultural marketplace system that helps farmers maximize their net profit through:
- **Net Profit Optimization** - Calculate real profit after all deductions
- **Reverse Commission Bidding** - Mandis compete to lower commission rates
- **Smart Logistics** - Automated transport cost calculation
- **Blockchain-Ready** - Transaction security with hash verification

## 🚀 Features

### For Farmers
- ✅ Create and manage crop lots
- ✅ View real-time profit comparisons across multiple mandis
- ✅ Accept best combined offers (mandi + logistics)
- ✅ Track transaction history
- ✅ Update transaction status

### For Agents (Mandi)
- ✅ View available crop lots
- ✅ Submit competitive bids with lower commission rates
- ✅ View competing bids
- ✅ L1 (lowest cost) selection

### For Logistics Providers
- ✅ View crop lots needing transport
- ✅ Submit transport bids (cost per km + delivery time)
- ✅ Compete for lowest transport cost

### System Features
- ✅ JWT Authentication
- ✅ Role-based access control
- ✅ Real-time profit calculations
- ✅ Transaction management
- ✅ Blockchain hash generation

## 🏗️ Architecture

```
Flutter App (Mobile)
        ↓
FastAPI Backend (Python)
        ↓
MySQL Database
```

## 📱 Tech Stack

### Frontend
- Flutter 3.9.2
- Provider (State Management)
- HTTP Client
- Flutter Secure Storage

### Backend
- FastAPI
- SQLAlchemy ORM
- JWT Authentication
- Bcrypt Password Hashing
- Python 3.14

### Database
- MySQL 8.0

## 🚀 Quick Start

### Prerequisites
- Python 3.14+
- MySQL 8.0+
- Flutter 3.9.2+

### Backend Setup

```bash
cd backend

# Install dependencies
pip install -r requirements.txt

# Configure .env file
DATABASE_URL=mysql+pymysql://root:yourpassword@localhost/fpis_db
SECRET_KEY=your_secret_key
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=60

# Create database
mysql -u root -p
CREATE DATABASE fpis_db;

# Run server
uvicorn app.main:app --reload
```

Backend will run on: http://127.0.0.1:8000

### Flutter Setup

```bash
cd mobile

# Install dependencies
flutter pub get

# Run app
flutter run -d chrome  # For web
flutter run -d windows # For Windows
```

## 🎬 Hackathon Demo Mode

The app includes a special **Hackathon Demo Mode** for quick presentations:

1. Launch the app
2. Select "Hackathon Demo" on the mode selection screen
3. Follow the 4-step interactive demo:
   - Step 1: Enter crop details
   - Step 2: View profit comparison
   - Step 3: **LIVE reverse bidding** (killer feature!)
   - Step 4: Secure transaction with blockchain hash

Perfect for 5-minute demos!

## 📊 Project Structure

```
agriculture/
├── backend/
│   ├── app/
│   │   ├── routes/          # API endpoints
│   │   ├── models.py        # Database models
│   │   ├── schemas.py       # Pydantic schemas
│   │   ├── auth.py          # Authentication logic
│   │   └── main.py          # FastAPI app
│   └── requirements.txt
│
├── mobile/
│   ├── lib/
│   │   ├── models/          # Data models
│   │   ├── services/        # API services
│   │   ├── providers/       # State management
│   │   └── screens/         # UI screens
│   └── pubspec.yaml
│
└── docs/                    # Documentation
```

## 🔐 API Endpoints

### Authentication
- `POST /auth/register` - Register user
- `POST /auth/login` - Login user

### Farmer
- `POST /farmer/lots` - Create crop lot
- `GET /farmer/lots` - Get all lots
- `GET /farmer/lots/{id}` - Get specific lot

### Agent (Mandi)
- `GET /agent/lots` - View open lots
- `POST /agent/bid` - Submit bid
- `GET /agent/bids/{lot_id}` - View bids

### Logistics
- `GET /logistics/lots` - View lots
- `POST /logistics/bid` - Submit bid
- `GET /logistics/bids/{lot_id}` - View bids

### Optimization
- `GET /optimize/{lot_id}` - Get optimization results

### Transaction
- `GET /transaction/best-offer/{lot_id}` - Get best combined offer
- `POST /transaction/accept/{lot_id}` - Accept transaction
- `GET /transaction/history` - Get transaction history
- `PATCH /transaction/{id}/status` - Update status

## 📖 Documentation

- [Phase 7 Complete Guide](PHASE_7_COMPLETE.md)
- [Testing Guide](TESTING_GUIDE.md)
- [Project Summary](PROJECT_SUMMARY.md)
- [Quick Reference](QUICK_REFERENCE.md)
- [Hackathon Demo Guide](HACKATHON_DEMO_GUIDE.md)

## 🧪 Testing

See [TESTING_GUIDE.md](TESTING_GUIDE.md) for complete testing instructions.

Quick test:
1. Start backend: `uvicorn app.main:app --reload`
2. Start Flutter: `flutter run -d chrome`
3. Use Hackathon Demo mode for quick testing

## 🎯 Key Innovations

1. **Net Profit Optimization** - Not just price, but actual profit after all costs
2. **Reverse Bidding** - Mandis compete to lower commission rates
3. **Live Profit Updates** - Real-time calculation as bids come in
4. **Blockchain-Ready** - SHA256 hash for transaction security
5. **Role-Based System** - Separate interfaces for farmers, agents, and logistics

## 🏆 Hackathon Ready

This project is optimized for hackathon presentations with:
- ✅ Working demo in 5 minutes
- ✅ Clear problem statement
- ✅ Visual impact (live profit increase)
- ✅ Scalable architecture
- ✅ Blockchain integration
- ✅ Professional UI/UX

## 📝 License

MIT License

## 👥 Contributors

- Jayachandran JK

## 🙏 Acknowledgments

Built for improving farmer income through technology and transparent market competition.

---

**Made with ❤️ for farmers**
