---
name: dual_user_e2e_tester
description: Execute and validate dual-user booking, acceptance, real-time sync, and concurrency behavior in the Handi app
auto_execution_mode: 0
---

## Test Account Provisioning (Required)

### Objective

Create deterministic test accounts with consistent roles and Firestore linkage.

---

### Step 1 — Create Firebase Auth Users

In Firebase Console → Authentication → Users → Add User:

Create:

- <customer.test@handiapp.com>
- <worker1.test@handiapp.com>
- <worker2.test@handiapp.com>

Password (for all):

```text
Test123!
```

---

### Step 2 — Capture UID (Critical)

After creating each user:

- Copy the **UID** from Firebase Authentication
- You will use this UID as the document ID in Firestore

⚠️ Do NOT generate random document IDs — must match UID exactly

---

### Step 3 — Create Firestore User Documents

In Firestore → `users` collection:

Create documents with **UID as document ID**:

#### Customer

```json
{
  "role": "customer",
  "email": "customer.test@handiapp.com",
  "createdAt": FieldValue.serverTimestamp()
}
```

#### Worker 1

```json
{
  "role": "worker",
  "email": "worker1.test@handiapp.com",
  "createdAt": FieldValue.serverTimestamp()
}
```

#### Worker 2

```json
{
  "role": "worker",
  "email": "worker2.test@handiapp.com",
  "createdAt": FieldValue.serverTimestamp()
}
```

---

### Step 4 — Validation (Do Not Skip)

Before running tests, verify:

- Each user can log in successfully
- `users/{uid}` document exists for each account
- Role field is correct (`customer` / `worker`)
- No duplicate or mismatched documents exist
- Firestore security rules allow read access for authenticated users

---

### Common Failure Modes (You WILL hit these if careless)

- UID mismatch → roles not loaded → app behaves incorrectly
- Missing Firestore document → null role → broken routing
- Wrong role → worker sees customer UI or vice versa
- Cached auth session → wrong user appears → false test results

---

### Optional (Professional Setup — Recommended)

Instead of manual creation, seed users programmatically:

```bash
firebase auth:import users.json --hash-algo=scrypt ...
```

Or use a small admin script (Node.js + Admin SDK) to:

- create users
- assign roles
- enforce schema consistency

---

## Status

- ✅ Workflow defined
- ✅ Architecture ready
- ⏳ Test accounts provisioning (blocking step)

---

## Next Action (No Discussion)

After accounts are created and validated:

→ Run `/dual_user_test`

---

## What Happens Next

If test passes:

- move to **worker live location streaming validation**
- then **UI hardening + error surfaces**
- then **subscription/paywall enforcement**

If test fails:

- isolate whether failure is:
  - transaction logic
  - stream handling
  - security rules
  - UI state sync

---

# Purpose

Execute a strict dual-user end-to-end validation of the booking system using separate customer and worker sessions.

# Test Goals

Validate:

- booking creation
- real-time job propagation
- worker acceptance flow
- customer live update flow
- concurrency safety
- security and failure handling

# Execution Rules

- Do not assume success from UI alone; verify Firestore state
- Do not stop at the happy path
- Record exact failures, not vague summaries
- Treat race conditions and auth violations as high priority
- If behavior differs from expected, report the exact step, observed result, and likely failure point

# Test Environment

Use one of:

- two Android emulators
- two physical devices
- one emulator and one physical device

Requirements:

- both sessions connected to the same Firebase project
- separate authenticated test accounts
- one account with `customer` role
- one account with `worker` role

# Launch Instructions

## Customer session

```bash
flutter run --debug -d <customer_device_id>
```

## Worker session

```bash
flutter run --debug -d <worker_device_id>
```

Confirm before testing:

- customer app opens with customer flow
- worker app opens with worker flow

# Test Scenario A: Booking Creation

## Steps

1. On the customer device, create a new booking
2. Enter valid category, schedule, and address
3. Submit the booking

## Verify

- a new Firestore document is created in `jobs`
- `customerId` matches the authenticated customer
- `status == pending`
- `workerId == null`
- `scheduledAt` is correctly populated
- `createdAt` and `updatedAt` exist
- coordinates and address are stored correctly if auto-location is enabled

# Test Scenario B: Worker Receives Job in Real Time

## Steps

1. Keep the worker jobs screen open
2. Observe pending jobs after customer creates booking

## Verify

- new job appears without manual refresh
- no duplicate job cards appear
- data shown in UI matches Firestore
- no stream, permission, or parsing errors occur

# Test Scenario C: Worker Accepts Job

## Steps

1. On the worker device, tap `Accept`
2. Wait for Firestore transaction completion

## Verify

- `status` changes from `pending` to `accepted`
- `workerId` equals the authenticated worker ID
- Firestore reflects the change immediately
- job is removed from pending list where applicable
- no second acceptance is possible

# Test Scenario D: Customer Sees Live Update

## Steps

1. Keep customer bookings or job detail screen open
2. Observe after worker accepts the job

## Verify

- status updates live to `accepted`
- assigned worker is reflected correctly
- no manual refresh is required
- no stale UI remains on screen

# Critical Concurrency Test: Double Acceptance

## Steps

1. Use two separate worker sessions
2. Load the same pending job on both
3. Tap `Accept` on both as close to simultaneously as possible

## Verify

- only one worker succeeds
- second worker gets a clear error message
- Firestore ends with one valid `workerId`
- no duplicate assignment occurs
- no invalid intermediate state is written

# Failure and Edge Case Checks

## Customer

- cannot create a booking when logged out
- cannot submit empty or invalid booking data
- cannot schedule a job in the past

## Worker

- cannot accept an already accepted job
- cannot update a job owned by another worker
- cannot bypass security rules

## Runtime / Network

- app does not crash on temporary connection loss
- streams recover after reconnect
- Firestore permission failures surface clearly
- stale cached state does not present invalid actions

# Required Evidence

Capture:

- Firestore document before worker acceptance
- Firestore document after worker acceptance
- customer UI screenshot
- worker UI screenshot
- any logs, exceptions, or permission failures

# Output Format

Return results in this structure:

## Result

- pass / fail

## Scenarios

- Scenario A:
- Scenario B:
- Scenario C:
- Scenario D:
- Concurrency Test:

## Failures

- exact step
- observed behavior
- expected behavior
- likely root cause

## Evidence

- screenshots collected
- Firestore state captured
- logs captured

# Success Criteria

The system passes only if:

- booking creation works correctly
- real-time synchronization works both ways
- job acceptance is single-winner
- UI and Firestore remain consistent
- no unauthorized writes succeed
- no crashes or unrecovered stream failures occur
