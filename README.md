# TreeTheCraft

A gallery and shop for an independent artist: buyers browse and buy original paintings and request custom commissions, and the artist manages everything from an admin panel.

| Part | Tech |
|---|---|
| App (Web, Android, iOS) | Flutter, Provider state management, responsive layouts with `LayoutBuilder` |
| API | Python FastAPI, Pydantic v2, JWT admin auth, CORS |
| Database | MongoDB through the Motor async driver |
| Images | Local upload endpoint plus static file serving (swappable for Cloudinary or Firebase) |

---

## 1. Folder structure

```
TreeTheCraft/
├── backend/
│   ├── app/
│   │   ├── main.py            # FastAPI app: CORS, /uploads static files, routers
│   │   ├── config.py          # Settings from .env
│   │   ├── database.py        # Motor client, indexes
│   │   ├── schemas.py         # Pydantic models (paintings, orders, commissions, auth)
│   │   ├── auth.py            # JWT create/verify, require_admin dependency
│   │   ├── storage.py         # Image validation + LocalImageStorage (swap point)
│   │   ├── utils.py           # ObjectId parsing, serialization
│   │   └── routers/
│   │       ├── auth.py        # POST /api/auth/login, GET /api/auth/me
│   │       ├── paintings.py   # Paintings CRUD
│   │       ├── orders.py      # Place / track / manage orders
│   │       ├── commissions.py # Commission requests
│   │       ├── uploads.py     # Image uploads
│   │       └── admin.py       # Dashboard stats
│   ├── uploads/               # Uploaded images (served at /uploads)
│   ├── requirements.txt
│   └── .env.example
└── frontend/
    ├── pubspec.yaml
    ├── test/widget_test.dart
    └── lib/
        ├── main.dart              # Creates services, runs the app
        ├── app.dart               # MultiProvider + MaterialApp
        ├── core/
        │   ├── config/api_config.dart   # Backend URL (override with --dart-define)
        │   ├── router/routes.dart       # Path-based routes (web deep links work)
        │   ├── theme/app_theme.dart     # Cream / charcoal / terracotta / sage
        │   ├── utils/                   # Formatters (₹), validators
        │   └── widgets/                 # Header, footer, image + zoom, picker, chips
        ├── data/
        │   ├── models/                  # Painting, Order, Commission, DashboardStats
        │   └── services/                # ApiClient (http) + domain services
        ├── providers/                   # Auth, Gallery, Cart, OrderHistory, Admin
        └── features/
            ├── splash/
            ├── gallery/                 # Home: hero, filters, responsive grid
            ├── painting_detail/         # Zoomable image, details, Buy / Add to cart
            ├── cart/                    # Cart, checkout, mock payment, success, my orders
            ├── commission/              # Commission request form + reference upload
            └── admin/                   # Login, dashboard, paintings, orders & commissions
```

---

## 2. Run the backend (FastAPI)

**Requirements:** Python 3.10 or newer, and MongoDB (a local install, Docker, or a free MongoDB Atlas cluster).

```bash
cd backend

# 1. Virtual environment
python3 -m venv .venv
source .venv/bin/activate            # Windows: .venv\Scripts\activate

# 2. Dependencies
pip install -r requirements.txt

# 3. Settings
cp .env.example .env                 # Windows: copy .env.example .env
#    then edit .env: set ADMIN_USERNAME, ADMIN_PASSWORD, JWT_SECRET, MONGO_URI
#    generate a secret with:
python -c "import secrets; print(secrets.token_urlsafe(48))"

# 4. MongoDB (skip if you use Atlas or already run MongoDB)
docker run -d --name treethecraft-mongo -p 27017:27017 mongo:7

# 5. Start the API
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

- API docs: http://localhost:8000/docs
- Health check: http://localhost:8000/
- `--host 0.0.0.0` lets a real phone on the same Wi-Fi reach the API.

### API reference

| Method | Path | Auth | Purpose |
|---|---|---|---|
| POST | `/api/auth/login` | none | `{username, password}` returns a JWT |
| GET | `/api/auth/me` | admin | Check the token |
| GET | `/api/paintings?category=&status=&search=` | none | List paintings |
| GET | `/api/paintings/{id}` | none | One painting |
| POST | `/api/paintings` | admin | Create |
| PUT | `/api/paintings/{id}` | admin | Edit (partial) |
| PATCH | `/api/paintings/{id}/status` | admin | Mark sold or available |
| DELETE | `/api/paintings/{id}` | admin | Delete |
| POST | `/api/uploads/painting-image` | admin | Multipart `file`, returns `{url}` |
| POST | `/api/uploads/reference-image` | none | Commission reference image |
| POST | `/api/orders` | none | Place an order. The paintings are marked sold atomically; you get a 409 if one was already sold |
| GET | `/api/orders/track/{id}?phone=` | none | A buyer views their own order |
| GET | `/api/orders?status=` | admin | All orders |
| PATCH | `/api/orders/{id}/status` | admin | pending, shipped, delivered or cancelled. Cancelling releases the paintings |
| POST | `/api/commissions` | none | Commission request |
| GET | `/api/commissions?status=` | admin | All requests |
| PATCH | `/api/commissions/{id}/status` | admin | new, in_progress or completed |
| GET | `/api/admin/stats` | admin | Dashboard numbers |

Prices are stored as whole rupees (INR). Image URLs are stored as server paths (`/uploads/paintings/<file>.jpg`), so changing the host doesn't break them.

---

## 3. Run the Flutter app

**Requirements:** Flutter 3.22 or newer (`flutter --version`).

```bash
cd frontend

# 1. Generate the platform folders (web/, android/, ios/).
#    Existing files in lib/ and test/ are kept.
flutter create --project-name treethecraft --platforms=web,android,ios .

# 2. Packages
flutter pub get
```

### Web

```bash
flutter run -d chrome
# Or point it at another backend:
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

### Android (emulator)

The app uses `http://10.0.2.2:8000` automatically, which is how the emulator reaches your computer.

Android blocks plain `http://` by default, so for local development add this to `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest ...>
    <uses-permission android:name="android.permission.INTERNET"/>
    <application
        android:usesCleartextTraffic="true"
        ... >
```

```bash
flutter run -d emulator-5554       # see `flutter devices`
```

### Real phone (Android or iOS)

Use your computer's LAN IP address and keep the API running with `--host 0.0.0.0`:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000
```

### iOS (simulator or device)

Add a photo-library permission (used by the image pickers) to `ios/Runner/Info.plist`:

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>Choose a painting photo or a reference image to upload.</string>
<key>NSCameraUsageDescription</key>
<string>Take a photo of a painting.</string>
```

For plain-http development against a LAN IP, also allow local networking:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsLocalNetworking</key>
    <true/>
</dict>
```

```bash
cd ios && pod install && cd ..
flutter run -d "iPhone 15"
```

### Release builds

```bash
flutter build web --dart-define=API_BASE_URL=https://api.yourdomain.com
flutter build apk --dart-define=API_BASE_URL=https://api.yourdomain.com
flutter build ipa --dart-define=API_BASE_URL=https://api.yourdomain.com
```

### Tests

```bash
flutter test
```

---

## 4. Using the app

1. Open the app and go to **Artist login**: on wide screens it's in the footer; on phones it's in the ☰ menu (or go to `/#/admin` on web). Log in with `ADMIN_USERNAME` and `ADMIN_PASSWORD` from `backend/.env`.
2. **Paintings → Add painting**: upload a photo, then fill in the title, medium, dimensions, ₹ price and story.
3. The painting appears in the gallery. Buyers can add it to the cart and check out with COD, UPI (mock) or Razorpay (mock). The painting is marked **Sold** as soon as the order is placed.
4. **Orders**: update each order from Pending to Shipped to Delivered. Cancelling an order puts its paintings back on sale.
5. **Commissions**: read each request, view the reference image and move it from New to In progress to Completed.

Buyers don't need accounts. Orders placed on a device appear under **My Orders** on that device; they're fetched by order id plus phone number.

---

## 5. Going to production

- **Secrets:** set a strong `ADMIN_PASSWORD` and a long random `JWT_SECRET`, and set `CORS_ORIGINS` to your real web domain.
- **HTTPS:** put the API behind HTTPS (for example Nginx or Caddy, or Render, Railway or Fly.io) and run it without `--reload`.
- **Real payments:** the payment dialog in `frontend/lib/features/cart/mock_payment_sheet.dart` is a placeholder. To go live:
  1. Add an endpoint that creates a Razorpay order with the Razorpay Python SDK.
  2. Open checkout with `razorpay_flutter` on mobile or Razorpay Checkout.js on web.
  3. Verify `razorpay_signature` on the server before setting `payment_status = "paid"` (see the comment in `backend/app/routers/orders.py`).
- **Image hosting:** to use Cloudinary or Firebase Storage, write a class with the same `save()` and `delete()` methods as `LocalImageStorage` in `backend/app/storage.py` and return it from `get_storage()`. Nothing else changes, because the app only ever handles image URLs.
- **Abuse protection:** the public reference-image upload and commission form have no rate limit. Add one (for example `slowapi`) before a public launch.
