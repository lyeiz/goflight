<p align="center">
  <img src="./docs/images/01_goflight_hero_banner.png" width="100%" alt="Go Flight Hero Showcase" />
</p>

<h1 align="center">Go Flight</h1>

<p align="center">
  <strong>Traveloka-Inspired Mobile Flight Booking App &amp; Relational MySQL Database System</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.2+-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/MySQL-InnoDB-4479A1?style=for-the-badge&logo=mysql&logoColor=white" alt="MySQL" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-0A58FF?style=for-the-badge" alt="Platform Android iOS" />
</p>

---

## Overview

**Go Flight** began as a **Database Systems (Basis Data) university capstone project in 2025**, originally designed around a normalized relational MySQL schema for airline reservations. It has since been **re-engineered into a lightweight, production-ready Flutter mobile application** with a clean Traveloka-inspired UI/UX, complete end-to-end booking workflows, local JSON state persistence, and mobile performance optimizations.

---

## App Showcase

### End-to-End Flight Booking Flow
<p align="center">
  <img src="./docs/images/02_booking_flow_showcase.png" width="100%" alt="End-to-End Flight Booking Flow" />
</p>

### TPayLater, Live Flight Status & Account Management
<p align="center">
  <img src="./docs/images/03_features_tpaylater_status.png" width="100%" alt="TPayLater, Live Flight Status & User Settings" />
</p>

---

## Key Features

- **Authentication & Persistent Sessions**: Animated splash screen, Email/Password sign-in with error feedback, simulated Google & Facebook OAuth flows, account registration, password reset, and automatic session persistence via `SharedPreferences`.
- **Home & Travel Discovery**: Floating destination search bar, quick-access hub (**Flight**, **My Trips**, **Flight Status**), interactive **Travel Sale** promo popup & voucher center, popular destination carousel (Mount Fuji, Bali, Singapore), and active trip shortcuts.
- **Flight Search Engine**:
  - Origin/destination selector with instant route swap (`↑↓`) and live IATA airport search (`CGK`, `NRT`, `DPS`, `SIN`, `KUL`, `JED`, `AMS`, etc.).
  - Custom calendar dialog, One-Way / Round-Trip toggle, passenger stepper, and cabin class selector (**Economy**, **Premium Economy**, **Business**).
- **Flight Results & Filtering**: Quick sorting/filtering (*Cheapest*, *Fastest*, *Morning*, *Promo*) with airline logos (Garuda Indonesia, Batik Air, Lion Air, Citilink, Singapore Airlines) and full route details.
- **Checkout & Seat Selection**:
  - Interactive **Aircraft Seat Map** picker, optional extra baggage (+10 kg), travel insurance add-on, and promo voucher validation (`TRAVELSALE50`, `GOFLIGHTNEW`, `TPAYLATER10`).
  - Multi-method checkout supporting **Visa**, **Mastercard**, **TPayLater**, **QRIS**, and **Bank Transfer / Virtual Account**.
- **Digital e-Ticket & My Trips Lifecycle**: QR Boarding Pass with one-tap **Online Check-In**, plus full management for *Upcoming*, *Completed* (with star ratings & reviews), *Cancelled*, and *Refunded* trips.
- **TPayLater & Saved Payments**: Credit limit progress tracker, instant limit increase workflow, active bill repayment, searchable PayLater history, and saved payment card management.
- **Live Flight Status & 24/7 Support**: Real-time flight status indicators (*On Time*, *Delayed*, *Cancelled*) with terminal/gate details, flight reminders, customer support channels (WhatsApp, Phone, Email), and an integrated **AI Travel Assistant**.
- **Multi-Currency & Localization**: Live currency conversion (`IDR`, `USD`, `SGD`, `JPY`), Indonesian/English language switching, privacy controls, and notification preferences.

---

## Relational Database Architecture (MySQL)

Designed for the **Database Systems Capstone Project**, the full schema is available in [go_flight_database.sql](./go_flight_database.sql) and documented in [MYSQL_DATABASE_DOCS.md](./MYSQL_DATABASE_DOCS.md).

<p align="center">
  <img src="./docs/images/04_database_architecture_card.png" width="100%" alt="MySQL Relational Database Architecture" />
</p>

- **12 Normalized Tables (InnoDB / UTF8MB4)**: `users`, `airlines`, `airports`, `flights`, `flight_seats`, `bookings`, `passengers`, `payments`, `payment_accounts`, `promotions`, `notifications`, `support_tickets`.
- **11 Foreign Key Relationships (1:M)** enforcing referential integrity across bookings, passengers, seats, and transactions.
- **3 Analytical Views**: `v_flight_details`, `v_booking_details`, `v_user_transactions`.
- **2 Stored Procedures**: `sp_get_available_flights` and `sp_create_booking`.
- **2 Automated Triggers**: `tr_booking_cancel_seats` (automatic seat quota restoration on cancellation) and `tr_update_promo_usage` (promo redemption tracking).

---

## Mobile Performance & Release Optimizations

- **Lightweight Asset Footprint (~507 KB total)**: High-resolution destination images compressed by >90% without sacrificing visual clarity.
- **Memory-Safe Image Decoding**: Capped Flutter `imageCache` (`35 MB / 60 entries`), applied `cacheWidth` across asset/file images, pre-cached critical above-the-fold assets during splash, and compressed profile photo uploads (`maxWidth: 600, quality: 80`).
- **Smooth Rendering**: Isolated scrollable list items and carousels with `RepaintBoundary` and non-listening state lookups (`AppStateScope.read`) for event callbacks.
- **Production Build Ready**: Configured Android R8 code & resource shrinking (`isMinifyEnabled`, `isShrinkResources`), portrait orientation lock, royal-blue cold-start launch theme, complete Android mipmap icons, and iOS camera/photo usage descriptions.

---

## Tech Stack

| Layer | Technology |
| :--- | :--- |
| **Mobile Framework** | Flutter (Material 3) & Dart 3.2+ |
| **State & Persistence** | `ChangeNotifier`, `InheritedNotifier`, `SharedPreferences` (JSON) |
| **Database Schema** | MySQL (InnoDB, UTF8MB4, Views, Stored Procedures, Triggers) |
| **Media & Device** | `image_picker`, `flutter_localizations` |
| **Design** | Figma UI/UX Specifications |

---

## Project Structure

```text
lib/
├── main.dart                  # App entry point, imageCache tuning & localization
├── theme/app_theme.dart       # Color palette, shadows & Material 3 theme tokens
├── database/                  # Airport directory, constants & promo catalog
├── models/                    # Domain models with JSON serialization & enums
├── state/                     # AppState (ChangeNotifier) & AppStateScope
├── services/                  # AI Travel Assistant & auth helper services
├── utils/                     # Currency/date formatters & localization delegate
├── widgets/                   # Custom calendar dialog, airline & card badges
└── pages/                     # Splash, Auth, Home, Search, Booking, Payment,
                               # e-Ticket, My Trips, Flight Status, TPayLater, Settings
```

---

## Getting Started

### Prerequisites
- Flutter SDK (`>=3.2.0`)
- Android Studio / Xcode (for emulator or physical device deployment)

### Run Locally

```bash
git clone https://github.com/lyeiz/goflight.git
cd goflight
flutter pub get
flutter run
```

### Build Optimized Release APK

```bash
flutter analyze
flutter test
flutter build apk --release --split-per-abi
```

### Demo Credentials
- **Email**: `demo@goflight.com`
- **Password**: `password123`
- *(Or sign in instantly using the simulated Google / Facebook login buttons or create a new account.)*

---

## Author

**Bayu Samudra (`lyeiz`)** — Informatics Engineering Student  
GitHub: [@lyeiz](https://github.com/lyeiz) · Email: `bayusamudrab08@gmail.com`
