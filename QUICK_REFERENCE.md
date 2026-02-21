# FPIS — Quick Reference Card 🚀

## 🏃 Quick Start Commands

### Start Backend
```bash
cd backend
uvicorn app.main:app --reload
```
**URL:** http://127.0.0.1:8000  
**Docs:** http://127.0.0.1:8000/docs

### Start Flutter
```bash
cd mobile
flutter run
```

---

## 🔑 Test Credentials

### Farmer
- Phone: `9876543210`
- Password: `farmer123`

### Agent
- Phone: `9876543211`
- Password: `agent123`

### Logistics
- Phone: `9876543212`
- Password: `logistics123`

---

## 📊 Quick Database Setup

```sql
-- Create database
CREATE DATABASE fpis_db;

-- Add mock mandi prices
USE fpis_db;
INSERT INTO mandi_prices (mandi_name, crop_type, price, commission_percent, handling_fee, distance_km)
VALUES 
('Delhi Mandi', 'Wheat', 2500.00, 2.5, 500.00, 50.0),
('Jaipur Mandi', 'Wheat', 2400.00, 3.0, 600.00, 80.0),
('Mumbai Mandi', 'Wheat', 2600.00, 2.0, 700.00, 120.0);
```

---

## 🎯 Complete Test Flow

### 1. Register Users (Swagger UI)
```
POST /auth/register
- Farmer: phone=9876543210, password=farmer123, role=farmer
- Agent: phone=9876543211, password=agent123, role=agent
- Logistics: phone=9876543212, password=logistics123, role=logistics
```

### 2. Farmer Creates Lot (Flutter)
```
Login → Add Crop → Fill Details → Submit
```

### 3. Agent Submits Bid (Swagger UI)
```
POST /auth/login (agent credentials)
POST /agent/bid
{
  "lot_id": 1,
  "commission_percent": 2.0,
  "handling_fee": 400.00
}
```

### 4. Logistics Submits Bid (Swagger UI)
```
POST /auth/login (logistics credentials)
POST /logistics/bid
{
  "lot_id": 1,
  "cost_per_km": 7.5,
  "estimated_time": 4
}
```

### 5. Farmer Views & Accepts (Flutter)
```
Dashboard → Click Lot → View Optimization → 
View Best Offer → Accept Transaction
```

### 6. Track Transaction (Flutter)
```
Dashboard → History Icon → View Transactions → Update Status
```

---

## 🔍 Quick Database Queries

### View All Data
```sql
SELECT * FROM users;
SELECT * FROM crop_lots;
SELECT * FROM mandi_bids;
SELECT * FROM logistics_bids;
SELECT * FROM transactions;
```

### View Transaction Details
```sql
SELECT 
    t.id, c.crop_type, c.quantity,
    u.name AS farmer, t.final_profit, t.status
FROM transactions t
JOIN crop_lots c ON t.lot_id = c.id
JOIN users u ON c.farmer_id = u.id;
```

### Reset All Data
```sql
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE transactions;
TRUNCATE TABLE logistics_bids;
TRUNCATE TABLE mandi_bids;
TRUNCATE TABLE crop_lots;
TRUNCATE TABLE users;
SET FOREIGN_KEY_CHECKS = 1;
```

---

## 🐛 Common Issues

| Issue | Solution |
|-------|----------|
| Backend not starting | Check if port 8000 is free |
| Flutter connection error | Ensure backend is running |
| No mandi bids | Submit bid using agent account |
| No logistics bids | Submit bid using logistics account |
| No mandi prices | Insert mock data in database |
| JWT expired | Login again |

---

## 📱 Key Screens

### Farmer Flow
```
Login → Dashboard → Add Crop → View Optimization → 
Best Offer → Accept → History
```

### Agent Flow
```
Login → Dashboard → View Lots → Submit Bid
```

### Logistics Flow
```
Login → Dashboard → View Lots → Submit Bid
```

---

## 🔐 API Authentication

### Get Token
```bash
POST /auth/login
{
  "phone": "9876543210",
  "password": "farmer123"
}
```

### Use Token
```bash
Authorization: Bearer <your_token_here>
```

---

## 📊 Phase 7 Endpoints (NEW)

```
GET  /transaction/best-offer/{lot_id}     # View best offer
POST /transaction/accept/{lot_id}         # Accept transaction
GET  /transaction/history                 # View history
GET  /transaction/{transaction_id}        # Get details
PATCH /transaction/{transaction_id}/status # Update status
```

---

## 🎨 Status Values

- `pending` - Initial state
- `accepted` - Farmer accepted offer
- `in_transit` - Goods being transported
- `completed` - Transaction finished
- `cancelled` - Transaction cancelled

---

## 📝 Quick Checklist

Before testing:
- [ ] MySQL running
- [ ] Database created
- [ ] Mock data inserted
- [ ] Backend running
- [ ] Flutter app running

For complete transaction:
- [ ] Farmer registered
- [ ] Agent registered
- [ ] Logistics registered
- [ ] Crop lot created
- [ ] Mandi bid submitted
- [ ] Logistics bid submitted
- [ ] Best offer viewed
- [ ] Transaction accepted

---

## 🚀 Deployment Checklist

- [ ] Update .env with production values
- [ ] Change CORS settings
- [ ] Use production database
- [ ] Enable HTTPS
- [ ] Set up proper logging
- [ ] Configure error monitoring
- [ ] Test all endpoints
- [ ] Build Flutter release APK

---

## 📞 Support Files

- `PHASE_7_COMPLETE.md` - Detailed Phase 7 docs
- `TESTING_GUIDE.md` - Complete testing guide
- `PROJECT_SUMMARY.md` - Full project overview
- `QUICK_REFERENCE.md` - This file

---

## 💡 Pro Tips

1. Always start backend before Flutter
2. Use Swagger UI for API testing
3. Check backend logs for errors
4. Use pull-to-refresh in Flutter
5. Test with multiple users
6. Keep database queries handy
7. Document any bugs found

---

**Keep this file handy for quick reference! 📌**
