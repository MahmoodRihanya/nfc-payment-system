# NFC Payment System

An electronic payment system built around physical **RFID/NFC** cards, built with **Flutter**. The repository contains two separate apps that share the same backend (not included in this repo — its address is configured via an environment variable):

| App | Description | Platforms |
|---|---|---|
| [`application/`](./application) | Cashier/customer app — balance inquiry, cashier login, NFC card scanning, top-up/withdraw, new card creation | Android, iOS, plus Web/Desktop |
| [`dashboard/`](./dashboard) | Admin dashboard (web) — branch, cashier, card, transaction, and settings management | Web (also Desktop) |

---

## Overview

The core idea: every customer holds a physical RFID/NFC card with a unique UID printed on its chip. A cashier scans the card using the phone's own NFC reader, the UID is identified, and the linked balance is looked up/topped-up/withdrawn from the server. Admins and super admins manage branches, staff, cards, and transactions from a separate web dashboard.

### Roles

- **Customer:** Look up a card's balance (by card number or UID) with no login required.
- **Cashier:** Logs in with a staff account, scans customer cards via NFC, and performs top-up/withdraw operations within their permissions and branch.
- **Business Admin (branch manager):** Manages their branch's cashiers, permissions, cards, and transactions.
- **Super Admin:** Manages all admins across the company and views stats per branch.

---

## Tech Stack

- **Flutter / Dart** (SDK `^3.8.1`) — used by both apps.
- **flutter_bloc / Cubit** — state management.
- **dio** — networking (REST API).
- **flutter_secure_storage** (mobile app) / **shared_preferences** (dashboard) — storing the login session (JWT).
- **nfc_manager** — reading RFID/NFC card UIDs via the phone's NFC.
- **flutter_dotenv** — reading environment config (server URL) from a `.env` file.
- **google_fonts** (Cairo / Tajawal) — Arabic typography identity.
- **qr_flutter / mobile_scanner** — generating and scanning QR codes (to simplify customer account activation).

The visual identity is inspired by the Syrian flag: flag green as the primary color, eagle gold as the accent, and star red for warnings and withdrawal actions.

---

## Project Structure

```
nfc-payment-system/
├── application/          # Cashier & customer app (Flutter)
│   └── lib/
│       ├── core/
│       │   ├── api/       # Network client and API routes
│       │   ├── nfc/        # UID-reading service via NFC
│       │   ├── storage/    # Secure session storage
│       │   ├── theme/      # Colors and theme
│       │   └── widgets/    # Shared UI widgets
│       └── features/
│           ├── admin/            # Create new card
│           ├── auth/             # Staff login
│           ├── balance_inquiry/  # Customer balance lookup (no account)
│           ├── cashier_scan/     # Card scan + top-up/withdraw
│           └── onboarding/       # Role selection screen (customer/staff)
│
└── dashboard/            # Admin dashboard (Flutter Web)
    └── lib/
        ├── core/          # Same core structure (api, storage, theme)
        └── features/
            ├── auth/          # Admin login
            ├── branches/      # Branch management
            ├── cards/         # Card management
            ├── cashiers/      # Cashier management and permissions
            ├── dashboard/     # Overall dashboard shell
            ├── settings/      # General settings (e-topup offers, ...)
            ├── super_admin/   # Company-wide admin management
            └── transactions/  # Transaction history
```

---

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`stable` channel, compatible with Dart `^3.8.1`).
- A backend server exposing a REST API compatible with the routes used here (`/auth`, `/cards`, `/transactions`, `/branches`, `/cashiers`, ...) — not included in this repository.
- An NFC-capable device/emulator to try card scanning (for the `application` app only).

---

## Setup & Running

### 1. Environment variables

Each app reads the server address from a `.env` file at its root. Create it manually in each folder:

```env
BASE_URL=https://your-api-domain.com
```

> Note: `.env` files are excluded from Git via `.gitignore` — never commit them, keep them local only.

### 2. Cashier/customer app (`application`)

```bash
cd application
flutter pub get
flutter run
```

To regenerate the app icon and splash screen after changing assets:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

### 3. Admin dashboard (`dashboard`)

```bash
cd dashboard
flutter pub get
flutter run -d chrome
```

---

## Key API Routes

| Route | Description |
|---|---|
| `POST /auth/login` | Staff/admin login |
| `GET /auth/me` | Current user info |
| `GET /customer/card-by-uid/{uid}` or `/customer/card/{cardNumber}` | Unauthenticated balance lookup |
| `GET /cards/by-uid/{uid}` | Look up a card by UID (within cashier permissions) |
| `POST /cards/by-uid/{uid}/topup` \| `/withdraw` | Top up / withdraw a card's balance via UID |
| `GET|POST /cards` | Card management |
| `GET /transactions` | Transaction history |
| `GET|POST /branches` | Branch management |
| `GET|POST /cashiers` | Cashier management and permissions |
| `GET /admin/super/admins` | Admin management (super admin) |
| `GET /health` | Server health check |

The full list is available in:
`application/lib/core/api/api_endpoints.dart` and `dashboard/lib/core/api/api_endpoints.dart`.

---

## Contributing

This project is under active development. Suggestions and pull requests are welcome — please open an issue to discuss any significant change before starting work on it.
