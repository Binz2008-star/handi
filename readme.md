# 🛠️ Handi – On-Demand Home Services App (UAE)

Handi connects **elders and families** with **trusted service providers** for household tasks.

Built for **speed, reliability, and real-world deployment in UAE**.

---

## 🚀 Core Value

- Elder-friendly UX (simple, large UI)
- Family-assisted booking
- Real-time worker tracking (WIP)
- Subscription-based services (WIP)
- UAE-ready (payments, compliance)

---

## 🧱 Tech Stack

| Layer        | Stack                      |
| ------------ | -------------------------- |
| Frontend     | Flutter                    |
| State        | Riverpod                   |
| Backend      | Firebase (Auth, Firestore) |
| Models       | Freezed                    |
| Maps         | Google Maps                |
| Location     | Geolocator                 |
| Payments     | Stripe / PayTabs           |
| Architecture | Clean Architecture         |

---

## 📁 Structure

```
lib/
├── core/providers/
├── data/{models,repositories,services}
├── features/{auth,customer,worker,shared}
└── main.dart
```

---

## ⚙️ Quick Start (DO THIS EXACTLY)

### 1. Install Flutter

```bash
flutter --version
```

If not installed:

```
C:\src\flutter
```

Add to PATH:

```
C:\src\flutter\bin
```

---

### 2. Install Dependencies

```bash
flutter pub get
```

---

### 3. Firebase Setup

```bash
flutterfire configure
```

Enable:

- Phone Auth
- Firestore

---

### 4. Run

```bash
flutter run
```

---

## 🔁 Current MVP Flow

### Customer

- Login (OTP)
- Create booking
- View jobs

### Worker

- Login
- View pending jobs
- Accept job (transaction-safe)

---

## 🔐 Firestore Schema

```json
jobs: {
  id,
  customerId,
  workerId,
  category,
  address,
  scheduledTime,
  status,
  createdAt
}
```

---

## ⚠️ Critical Gaps (BLOCKERS)

These are not optional:

### 1. ❌ No Security Rules

Anyone can:

- accept any job
- modify data

👉 Must fix before any real usage

---

### 2. ❌ Fake Booking Flow

Current UI uses:

```dart
Quick Test Booking
```

👉 Not usable. Replace immediately.

---

### 3. ❌ No Subscription Enforcement

Business model not implemented yet.

---

## 🧪 Test Flow

1. Customer → create job
2. Worker → sees job
3. Worker → accepts
4. Verify Firestore update

---

## 🧠 Architecture Rules

- UI = dumb
- Services = business logic
- Repos = data layer
- All critical writes = transactions

---

## 🚫 Do NOT Do

- Firestore calls inside UI
- Non-transaction job updates
- Hardcoded values
- Mixing UI + business logic

---

## � Roadmap

### Immediate (NEXT)

- Booking Creation Screen (real UI)
- Firestore Security Rules
- Role Selection

### Next

- Job Detail Screen
- Live Tracking
- Subscription System

### Later

- Arabic UI
- Accessibility (elder UX)
- Admin tools

---

## 👤 Author

**Robin Edwan**

---

## 🧭 Direction

Handi is not just a marketplace.

It is positioning toward:

- Municipality integration
- Regulated service infrastructure
- Long-term B2G expansion

---

## Final Assessment

### Strong

- Clean architecture
- Correct use of transactions
- Proper separation of concerns

### Weak

- Security is open → high risk
- UX is placeholder → not usable
- Core monetization missing

---

## Next Step

Stop polishing docs.

Build:

👉 **Booking Creation Screen (real flow)**

If you're serious about shipping, this is the next move.
