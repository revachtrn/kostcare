# API Contract — KostCare

## Base URL
`http://192.168.1.29:8000/api`

All endpoints use JSON (`Content-Type: application/json`) and Bearer token authentication via `Authorization: Bearer <token>` header where applicable.

---

## 1. Auth

### Register
- **Method**: `POST`
- **URL**: `/api/auth/register`
- **Auth**: Public (no auth required)
- **Request Body**:
  ```json
  {
    "name": "string",
    "email": "string",
    "password": "string",
    "password_confirmation": "string"
  }
  ```
- **Response (201)**:
  ```json
  {
    "token": "string",
    "user": {
      "id": "integer",
      "name": "string",
      "email": "string"
    }
  }
  ```
- **Validation**:
  - name required, max 255 chars
  - email required, valid format, unique
  - password minimum 6 chars
  - password_confirmation must match password
- **Error Responses**:
  - 422 Unprocessable Entity: validation errors

### Login
- **Method**: `POST`
- **URL**: `/api/auth/login`
- **Auth**: Public (no auth required)
- **Request Body**:
  ```json
  {
    "email": "string",
    "password": "string"
  }
  ```
- **Response (200)**:
  ```json
  {
    "token": "string",
    "user": {
      "id": "integer",
      "name": "string",
      "email": "string"
    }
  }
  ```
- **Error Responses**:
  - 401 Unauthorized: invalid credentials

---

## 2. Kos (Boarding House Listings)

### Get All Kos
- **Method**: `GET`
- **URL**: `/api/kos`
- **Auth**: Public (no auth required in current Flutter implementation; add token for user-specific listings)
- **Query Parameters**: optional filters (category, search)
- **Response (200)**:
  ```json
  {
    "data": [
      {
        "id": "integer",
        "name": "string",
        "description": "string|null",
        "address": "string",
        "image": "string",
        "created_at": "datetime"
      }
    ]
  }
  ```
- **Error Responses**: 500

### Get Kos Detail
- **Method**: `GET`
- **URL**: `/api/kos/{id}`
- **Auth**: Public (no auth required in current Flutter implementation)
- **URL Parameters**: `id` (integer)
- **Response (200)**:
  ```json
  {
    "data": {
      "id": "integer",
      "name": "string",
      "description": "string|null",
      "address": "string",
      "image": "string",
      "services": [...],
      "created_at": "datetime"
    }
  }
  ```
- **Error Responses**:
  - 404 Not Found: kos not found

---

## 3. Services (Cleaning & Laundry)

### Get All Services
- **Method**: `GET`
- **URL**: `/api/services`
- **Auth**: Bearer token recommended for user-specific pricing
- **Response (200)**:
  ```json
  {
    "data": [
      {
        "id": "integer",
        "name": "string",
        "category": "enum ['cleaning', 'laundry']",
        "short_desc": "string",
        "detail_desc": "string",
        "price": "integer",
        "unit": "string",
        "image": "string",
        "includes": ["string"],
        "addons": [
          {
            "id": "integer",
            "name": "string",
            "price": "integer"
          }
        ],
        "rating": "float",
        "review_count": "integer"
      }
    ]
  }
  ```
- **Error Responses**: 500

### Get Service Detail
- **Method**: `GET`
- **URL**: `/api/services/{id}`
- **Auth**: Public
- **URL Parameters**: `id` (integer)
- **Response (200)**:
  ```json
  {
    "data": {
      "id": "integer",
      "name": "string",
      "category": "enum ['cleaning', 'laundry']",
      "short_desc": "string",
      "detail_desc": "string",
      "price": "integer",
      "unit": "string",
      "image": "string",
      "includes": ["string"],
      "addons": [
        {
          "id": "integer",
          "name": "string",
          "price": "integer"
        }
      ],
      "rating": "float",
      "review_count": "integer"
    }
  }
  ```
- **Error Responses**:
  - 404 Not Found: service not found

---

## 4. Booking

### Create Booking
- **Method**: `POST`
- **URL**: `/api/orders`
- **Auth**: Bearer token (required)
- **Request Body**:
  ```json
  {
    "kos_id": "integer",
    "schedule_id": "integer",
    "notes": "string|null"
  }
  ```
- **Response (201)**:
  ```json
  {
    "code": "string",     // e.g. "KC2026121401"
    "data": {
      "service": { ... },
      "addons": [...],
      "date": "datetime",
      "time_slot": "string",   // e.g. "09.00 - 11.00"
      "petugas_pref": "string", // 'Perempuan', 'Laki-laki', 'Bebas'
      "address": "string",
      "notes": "string|null"
    },
    "va_number": "string",
    "payment_method": "string", // 'qris' or 'va'
    "status": "string"          // 'menungguPembayaran'
  }
  ```
- **Validation**:
  - kos_id must exist
  - schedule_id must exist and be available
  - address must not be empty
  - date must be within valid range (today to 60 days ahead)
- **Error Responses**:
  - 422 Unprocessable Entity: validation errors
  - 409 Conflict: schedule already booked

---

## 5. Order History

### Get My Orders
- **Method**: `GET`
- **URL**: `/api/orders`
- **Auth**: Bearer token (required)
- **Response (200)**:
  ```json
  {
    "data": [
      {
        "id": "integer",
        "code": "string",
        "service": { ... },
        "total": "integer",
        "payment_method": "string",
        "status": "string",       // enum: menungguPembayaran, diproses, dalamPerjalanan, selesai, dibatalkan
        "va_number": "string|null",
        "created_at": "datetime",
        "rating": {
          "service_rating": "integer|null",
          "petugas_rating": "integer|null",
          "review": "string|null"
        }
      }
    ]
  }
  ```
- **Error Responses**: 401 if token invalid/expired

---

## 6. Payment & VA Status

### Check Payment Status
- **Method**: `GET`
- **URL**: `/api/payment/status/{va_number}`
- **Auth**: Bearer token (optional, for user-specific tracking)
- **URL Parameters**: `va_number` (string)
- **Response (200)**:
  ```json
  {
    "status": "string",       // 'pending', 'paid', 'expired', 'cancelled'
    "paid_at": "datetime|null",
    "order_code": "string"
  }
  ```
- **Error Responses**:
  - 404: VA number not found

---

## 7. Rating & Review

### Submit Rating & Review
- **Method**: `POST`
- **URL**: `/api/orders/{order_id}/rating`
- **Auth**: Bearer token (required)
- **URL Parameters**: `order_id` (integer)
- **Request Body**:
  ```json
  {
    "service_rating": "integer",    // 1-5
    "petugas_rating": "integer",    // 1-5
    "review": "string|null"
  }
  ```
- **Response (200)**:
  ```json
  {
    "message": "string",
    "order": {
      "service_rating": "integer",
      "petugas_rating": "integer",
      "review": "string"
    }
  }
  ```
- **Validation**:
  - service_rating required, 1-5
  - petugas_rating required, 1-5
  - review optional, max 500 chars
- **Error Responses**:
  - 422: validation errors
  - 403: order not completed or already reviewed

---

## Data Relationships

| Relation | Type | Description |
|---|---|---|
| User → Orders | 1:N | A user has many orders |
| Kos → Services | 1:N | A kos has many available services |
| Service → Addons | 1:N | A service has many optional addons |
| Order → Order Items | 1:1 | An order contains one service with addons |
| Order → Rating | 1:1 | An order has optional service + petugas ratings |
| Payment → Order | 1:1 | A payment is tied to one order via va_number |

---

## Error Response Format

All error responses follow a consistent structure:

```json
{
  "message": "string",
  "errors": {
    "field": ["string"]
  },
  "status_code": integer
}
```

Example validation error (422):
```json
{
  "message": "Validation failed",
  "errors": {
    "email": ["The email has already been taken."],
    "password": ["The password must be at least 6 characters."]
  },
  "status_code": 422
}
```

---

## Authentication (Laravel Sanctum)

- Token-based authentication using Laravel Sanctum
- Token passed in `Authorization: Bearer <token>` header
- Tokens can be issued per device or as personal access tokens
- Token expiry: configurable, typically 24-60 hours
- Revocation: users can revoke tokens from their profile

---

## Feature Flows

### Auth Flow
1. User registers → receives token → token stored in Flutter `ApiService._token`
2. User logs in → receives token → token stored in Flutter `ApiService._token`
3. Token set via `ApiService.setToken(token)` when loading from storage
4. All subsequent requests include `Authorization: Bearer $_token`
5. User logs out → token cleared

### Booking Flow
1. User selects service → navigates to detail → selects addons
2. User navigates to BookingScreen → selects date, time slot, petugas preference, address
3. User navigates to CheckoutScreen → selects payment method (QRIS or VA)
4. Order created via `POST /api/orders` with `kos_id`, `schedule_id`, `notes`
5. User receives `va_number` or QR payload
6. PaymentScreen starts 15-minute timer, checks status via API
7. On payment success → order status updates → user navigates to OrdersScreen
8. After completion → user can rate & review

### Rating & Review Flow
1. Order status becomes `selesai`
2. User navigates to RatingScreen
3. User selects service rating, petugas rating, writes optional review
4. Submits via `POST /api/orders/{order_id}/rating`
5. Order marked as reviewed → user navigates to OrdersScreen

### Order History Flow
1. User logs in
2. `GET /api/orders` fetches user's orders
3. Orders listed with status chips
4. Active orders show progress timeline
5. Completed orders allow rating/review if not yet reviewed
6. Cancelled orders shown with reason

---

## Versioning

API versioning strategy: **v1** (implicit, no version segment in URL for now)
- Current base: `http://192.168.1.29:8000/api`
- Future: `http://192.168.1.29:8000/api/v1/...` if breaking changes needed

---

## Notes for Implementation

1. All timestamps use ISO 8601 format in JSON
2. Integer IDs use auto-increment MySQL primary keys
3. Enum values use snake_case in DB, human-readable strings in API responses
4. VA numbers are simulated 5-digit prefixes + sequence + account number
5. Payment 15-minute timeout enforced on server side (reset on each status check)
6. Rate limiting: 60 requests/minute per IP, 10 requests/minute per token