# FPIS — Complete System Testing Guide

## 🚀 Quick Start

### 1. Start Backend
```bash
cd backend
uvicorn app.main:app --reload
```
Backend will run on: http://127.0.0.1:8000

### 2. Start Flutter App
```bash
cd mobile
flutter run
```

---

## 📋 Test Scenario: Complete Flow

### Step 1: Create Test Users

Open Swagger UI: http://127.0.0.1:8000/docs

#### Create Farmer
```json
POST /auth/register
{
  "name": "Ramesh Kumar",
  "phone": "9876543210",
  "password": "farmer123",
  "role": "farmer"
}
```

#### Create Agent (Mandi)
```json
POST /auth/register
{
  "name": "Mandi Agent 1",
  "phone": "9876543211",
  "password": "agent123",
  "role": "agent"
}
```

#### Create Logistics Provider
```json
POST /auth/register
{
  "name": "Transport Co",
  "phone": "9876543212",
  "password": "logistics123",
  "role": "logistics"
}
```

---

### Step 2: Add Mock Mandi Price Data

Run this SQL in your MySQL:

```sql
USE fpis_db;

INSERT INTO mandi_prices (mandi_name, crop_type, price, commission_percent, handling_fee, distance_km)
VALUES 
('Delhi Mandi', 'Wheat', 2500.00, 2.5, 500.00, 50.0),
('Jaipur Mandi', 'Wheat', 2400.00, 3.0, 600.00, 80.0),
('Mumbai Mandi', 'Wheat', 2600.00, 2.0, 700.00, 120.0),
('Delhi Mandi', 'Rice', 3000.00, 2.5, 500.00, 50.0),
('Jaipur Mandi', 'Rice', 2900.00, 3.0, 600.00, 80.0);
```

---

### Step 3: Test in Flutter App

#### A. Login as Farmer
- Phone: `9876543210`
- Password: `farmer123`

#### B. Create Crop Lot
1. Click "Add Crop" button
2. Fill details:
   - Crop Type: `Wheat`
   - Quantity: `100`
   - Quality Grade: `A`
   - Location: `Punjab`
   - Storage: `Yes`
3. Submit

#### C. View Optimization
1. Click on the created crop lot
2. See mandi price comparisons
3. Note the best profit option

---

### Step 4: Submit Bids (Backend)

#### Login as Agent
```json
POST /auth/login
{
  "phone": "9876543211",
  "password": "agent123"
}
```
Copy the `access_token`

#### Submit Mandi Bid
```json
POST /agent/bid
Authorization: Bearer <agent_token>
{
  "lot_id": 1,
  "commission_percent": 2.0,
  "handling_fee": 400.00
}
```

#### Login as Logistics Provider
```json
POST /auth/login
{
  "phone": "9876543212",
  "password": "logistics123"
}
```
Copy the `access_token`

#### Submit Logistics Bid
```json
POST /logistics/bid
Authorization: Bearer <logistics_token>
{
  "lot_id": 1,
  "cost_per_km": 7.5,
  "estimated_time": 4
}
```

---

### Step 5: View Best Offer (Flutter)

1. Go back to farmer dashboard
2. Click on the crop lot
3. Click "View Best Combined Offer"
4. Review:
   - Best mandi bid details
   - Best logistics bid details
   - Final net profit
5. Click "Accept Offer"
6. Confirm acceptance

---

### Step 6: View Transaction History

1. Click history icon in farmer dashboard
2. See the accepted transaction
3. Update status using menu:
   - Mark In Transit
   - Mark Completed
   - Cancel

---

## 🧪 API Testing Checklist

### Authentication ✅
- [ ] Register farmer
- [ ] Register agent
- [ ] Register logistics provider
- [ ] Login with each role
- [ ] JWT token received

### Farmer APIs ✅
- [ ] Create crop lot
- [ ] Get my lots
- [ ] Get specific lot

### Agent APIs ✅
- [ ] View all open lots
- [ ] Submit mandi bid
- [ ] View bids for a lot

### Logistics APIs ✅
- [ ] View all lots
- [ ] Submit logistics bid
- [ ] View logistics bids for a lot

### Optimization APIs ✅
- [ ] Get optimization results for a lot

### Transaction APIs ✅ (Phase 7)
- [ ] Get best offer for a lot
- [ ] Accept transaction
- [ ] Get transaction history
- [ ] Get specific transaction
- [ ] Update transaction status

---

## 🐛 Common Issues & Solutions

### Issue 1: "No mandi bids available"
**Solution:** Submit at least one mandi bid using agent account

### Issue 2: "No logistics bids available"
**Solution:** Submit at least one logistics bid using logistics provider account

### Issue 3: "No mandi price data available"
**Solution:** Insert mock data into `mandi_prices` table (see Step 2)

### Issue 4: "Transaction already exists"
**Solution:** Each lot can only have one transaction. Create a new lot or delete existing transaction

### Issue 5: Connection refused
**Solution:** Ensure backend is running on http://127.0.0.1:8000

### Issue 6: JWT token expired
**Solution:** Login again to get a new token

---

## 📊 Database Verification

### Check All Tables
```sql
USE fpis_db;

-- Users
SELECT id, name, phone, role FROM users;

-- Crop Lots
SELECT * FROM crop_lots;

-- Mandi Prices
SELECT * FROM mandi_prices;

-- Mandi Bids
SELECT * FROM mandi_bids;

-- Logistics Bids
SELECT * FROM logistics_bids;

-- Transactions
SELECT * FROM transactions;
```

### View Complete Transaction Details
```sql
SELECT 
    t.id AS transaction_id,
    c.crop_type,
    c.quantity,
    u.name AS farmer_name,
    mb.commission_percent,
    mb.handling_fee,
    lb.cost_per_km,
    lb.estimated_time,
    t.final_profit,
    t.status,
    t.created_at
FROM transactions t
JOIN crop_lots c ON t.lot_id = c.id
JOIN users u ON c.farmer_id = u.id
LEFT JOIN mandi_bids mb ON t.selected_mandi = mb.id
LEFT JOIN logistics_bids lb ON t.selected_logistics = lb.id;
```

---

## 🎯 Expected Results

### Best Offer Calculation Example:

**Given:**
- Crop: Wheat, 100 quintals
- Mandi Price: ₹2500/quintal
- Best Mandi Bid: 2% commission + ₹400 handling fee
- Best Logistics Bid: ₹7.5/km, Distance: 50km

**Calculation:**
```
Gross Revenue = 2500 × 100 = ₹250,000

Mandi Cost:
  Commission = (2500 × 100 × 2) / 100 = ₹5,000
  Handling Fee = ₹400
  Total Mandi Cost = ₹5,400

Transport Cost = 7.5 × 50 × 100 = ₹37,500

Total Costs = 5,400 + 37,500 = ₹42,900

Final Profit = 250,000 - 42,900 = ₹207,100
```

---

## 📱 Flutter Testing Checklist

### Screens to Test:
- [ ] Splash Screen
- [ ] Login Screen
- [ ] Register Screen
- [ ] Farmer Dashboard
- [ ] Add Crop Lot Screen
- [ ] Optimization Result Screen
- [ ] **Best Offer Screen** (Phase 7)
- [ ] **Transaction History Screen** (Phase 7)
- [ ] Agent Dashboard
- [ ] Submit Bid Screen
- [ ] Logistics Dashboard
- [ ] Submit Logistics Bid Screen

### Features to Test:
- [ ] User registration
- [ ] User login
- [ ] Auto-login on app restart
- [ ] Logout
- [ ] Create crop lot
- [ ] View crop lots
- [ ] View optimization results
- [ ] **View best combined offer** (Phase 7)
- [ ] **Accept transaction** (Phase 7)
- [ ] **View transaction history** (Phase 7)
- [ ] **Update transaction status** (Phase 7)
- [ ] Submit mandi bid (agent)
- [ ] Submit logistics bid (logistics)
- [ ] Pull to refresh
- [ ] Error handling
- [ ] Loading states

---

## 🔄 Reset Database (If Needed)

```sql
USE fpis_db;

-- Clear all data
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE transactions;
TRUNCATE TABLE logistics_bids;
TRUNCATE TABLE mandi_bids;
TRUNCATE TABLE crop_lots;
TRUNCATE TABLE users;
TRUNCATE TABLE mandi_prices;
SET FOREIGN_KEY_CHECKS = 1;

-- Re-insert mandi prices
INSERT INTO mandi_prices (mandi_name, crop_type, price, commission_percent, handling_fee, distance_km)
VALUES 
('Delhi Mandi', 'Wheat', 2500.00, 2.5, 500.00, 50.0),
('Jaipur Mandi', 'Wheat', 2400.00, 3.0, 600.00, 80.0),
('Mumbai Mandi', 'Wheat', 2600.00, 2.0, 700.00, 120.0);
```

---

## 📝 Test Report Template

```
Date: ___________
Tester: ___________

Backend Status: [ ] Running [ ] Not Running
Flutter Status: [ ] Running [ ] Not Running

Phase 1 - Authentication: [ ] Pass [ ] Fail
Phase 2 - Crop Lots: [ ] Pass [ ] Fail
Phase 3 - Mandi Prices: [ ] Pass [ ] Fail
Phase 4 - Optimization: [ ] Pass [ ] Fail
Phase 5 - Mandi Bidding: [ ] Pass [ ] Fail
Phase 6 - Logistics Bidding: [ ] Pass [ ] Fail
Phase 7 - Transactions: [ ] Pass [ ] Fail

Issues Found:
1. ___________
2. ___________
3. ___________

Notes:
___________
```

---

## ✅ Success Criteria

Your system is working correctly if:

1. ✅ Users can register and login with different roles
2. ✅ Farmers can create crop lots
3. ✅ Farmers can view optimization results
4. ✅ Agents can submit mandi bids
5. ✅ Logistics providers can submit logistics bids
6. ✅ **Farmers can view best combined offer** (Phase 7)
7. ✅ **Farmers can accept transactions** (Phase 7)
8. ✅ **Farmers can view transaction history** (Phase 7)
9. ✅ **Transaction status can be updated** (Phase 7)
10. ✅ All calculations are correct

---

## 🎉 Next Steps After Testing

Once testing is complete:

1. **Fix any bugs found**
2. **Add more test data**
3. **Test edge cases**
4. **Prepare for deployment**
5. **Consider optional enhancements**

---

**Happy Testing! 🚀**
