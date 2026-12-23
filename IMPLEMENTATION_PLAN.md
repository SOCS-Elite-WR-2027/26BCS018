# SpareSwap — Implementation Plan

## 1. Goal & Scope
**SpareSwap** is a local marketplace app for buyers and sellers of used **car and bike spare parts**.
- **v1 (Local Marketplace Demo):** Fully usable offline-first Flutter & Dart app with seeded local demo listings, photo selection, compatibility search, pickup arrangements, and seller ratings.
- **Future Multi-User Networking:** All data access is abstracted behind repository interfaces (`SpareSwapRepository`) so a remote REST/WebSocket backend can be plugged in later without rewriting UI or domain logic.
- **No paid dependencies:** Only free, open-source packages are used.

---

## 2. Screens & Bottom Navigation

### Bottom Navigation (4 Tabs)
1. **Browse** — Home feed of used car & bike parts with quick category chips and compatibility search bar.
2. **Sell** — Create a new photo listing with vehicle fitment, condition, price, and pickup locality.
3. **Pickups** — Manage buyer and seller pickup arrangements (`Pending`, `Confirmed`, `Completed`, `Cancelled`, `Declined`).
4. **Profile** — Local user switcher (demo buyer/seller), my listings, seller ratings & reviews, and light/dark theme toggle.

### Secondary / Detail Screens
- **Listing Detail Screen** — Full photo gallery, price, condition badge, exact compatible vehicle(s), seller rating summary, and **Request Pickup** action.
- **Search & Compatibility Filter Sheet/Screen** — Filter by keyword, vehicle type (Car/Bike), make, model, year, part category, condition, and price range.
- **Pickup Request Form** — Select preferred date, time window, pickup area/landmark, and note.
- **Rate Seller Dialog/Screen** — Submit 1–5 star rating and optional short review for a completed pickup.
- **Seller Profile Screen** — Seller's active listings, average rating, review count, and review history.

---

## 3. Project Architecture (`Source-Code/lib/`)

Clean separation of concerns with no business logic inside widgets:

```text
Source-Code/lib/
├── main.dart
├── app.dart                          # MaterialApp, routing, theme mode
├── theme/
│   └── app_theme.dart                # Material 3 light & dark themes
├── models/                           # Immutable domain models + validation
│   ├── user.dart
│   ├── vehicle.dart
│   ├── part.dart
│   ├── fitment_record.dart
│   ├── listing.dart
│   ├── pickup_request.dart
│   └── review.dart
├── repositories/                     # Interfaces + local SQLite implementation
│   ├── spare_swap_repository.dart    # Abstract contract (swappable for remote API)
│   ├── local_sqlite_repository.dart  # Offline-first SQLite implementation
│   └── seed_data.dart                # Realistic car & bike demo seed data
├── services/                         # Platform/device & helper services
│   ├── database_service.dart         # SQLite schema, migrations, connection
│   ├── image_service.dart            # image_picker wrapper (gallery/camera/web)
│   ├── notification_service.dart     # flutter_local_notifications wrapper
│   └── validation_service.dart       # Shared field & state transition validation
├── widgets/                          # Reusable UI components
│   ├── listing_card.dart
│   ├── condition_badge.dart
│   ├── rating_stars.dart
│   ├── pickup_status_chip.dart
│   ├── filter_chip_bar.dart
│   └── empty_state_view.dart
└── screens/                          # Feature screens
    ├── home_shell.dart               # Scaffold + BottomNavigationBar
    ├── browse_screen.dart
    ├── compatibility_filter_sheet.dart
    ├── listing_detail_screen.dart
    ├── create_listing_screen.dart
    ├── pickups_screen.dart
    ├── pickup_request_screen.dart
    ├── profile_screen.dart
    ├── seller_profile_screen.dart
    └── rate_seller_screen.dart
```

---

## 4. Domain Models (Stable IDs & Validation)

All entities use **stable string IDs** (UUID v4 for newly created records; deterministic string IDs for seed data) and expose `validate()` / `toMap()` / `fromMap()` methods:

| Model | Key Fields | Validation Rules |
| :--- | :--- | :--- |
| **`User`** | `id`, `name`, `phone`, `locality`, `role` (`buyer`/`seller`/`both`), `createdAt` | Non-empty `name`; valid `locality`; unique `id` |
| **`Vehicle`** | `id`, `type` (`car`/`bike`), `make`, `model`, `yearStart`, `yearEnd` | Non-empty `make`/`model`; `1980 <= yearStart <= yearEnd <= 2030` |
| **`Part`** | `id`, `name`, `category` (Engine, Brakes, Electrical, Body, Tyres, Other), `partNumber` (optional), `description` | Non-empty `name`; valid `category` enum |
| **`FitmentRecord`** | `id`, `partId`, `vehicleId`, `fitmentNote` | Valid `partId` and `vehicleId` foreign keys; unique `(partId, vehicleId)` pair |
| **`Listing`** | `id`, `sellerId`, `partId`, `vehicleId`, `title`, `price`, `condition` (`likeNew`/`good`/`fair`/`forParts`), `photoPaths`, `locality`, `status` (`active`/`sold`/`archived`), `createdAt` | Non-empty `title` & `locality`; `price > 0`; `photoPaths.isNotEmpty`; valid `condition` & `status` |
| **`PickupRequest`** | `id`, `listingId`, `buyerId`, `sellerId`, `preferredDate`, `timeWindow`, `pickupArea`, `note`, `status` (`pending`/`confirmed`/`completed`/`cancelled`/`declined`), `createdAt`, `updatedAt` | `buyerId != sellerId`; non-empty `preferredDate`, `timeWindow`, `pickupArea`; enforced status transitions (`pending` → `confirmed`/`declined`/`cancelled`; `confirmed` → `completed`/`cancelled`) |
| **`Review`** | `id`, `pickupRequestId`, `listingId`, `sellerId`, `buyerId`, `rating` (1–5), `comment`, `createdAt` | `1 <= rating <= 5`; unique `pickupRequestId` (prevents duplicate reviews); pickup must be `completed` |

---

## 5. Free, Compatible Packages

| Need | Package | Notes |
| :--- | :--- | :--- |
| Image selection | `image_picker` | Supports Android & Web gallery/camera picking; free & official |
| Local SQLite DB | `sqflite` + `path` | Standard Flutter SQLite persistence for Android; web falls back to in-memory/local repository if needed |
| Local notifications | `flutter_local_notifications` | Free local alerts for pickup status updates (no paid push service) |
| Stable IDs | `uuid` | Generates UUID v4 IDs offline |
| Date/currency formatting | `intl` | Clean price and pickup timestamp formatting |

*No paid SDKs, cloud services, or proprietary API keys are required.*

---

## 6. Milestones (M1–M6)

| Milestone | Deliverable | Screenshot | Verification |
| :--- | :--- | :--- | :--- |
| **M1 — Foundation & Theme** | `flutter create`, Material 3 light/dark theme, bottom navigation shell (`Browse`, `Sell`, `Pickups`, `Profile`), domain models + validation unit tests | `01-shell-theme.png` | `flutter analyze`, `flutter test` |
| **M2 — Persistence & Seed Data** | `SpareSwapRepository` interface, `DatabaseService`, `LocalSqliteRepository`, realistic car & bike seed data | `02-browse-feed.png` | `flutter analyze`, `flutter test` |
| **M3 — Compatibility Search** | Keyword search + multi-filter sheet (Car/Bike, make, model, year, category, condition, price range) + empty states | `03-compatibility-search.png` | `flutter analyze`, `flutter test` |
| **M4 — Photo Listings** | Listing Detail screen + Create/Edit/Delete/Mark-Sold photo listing flow using `ImageService` (`image_picker`) | `04-create-listing.png` | `flutter analyze`, `flutter test` |
| **M5 — Pickup Arrangements** | Request Pickup form, buyer/seller pickup lifecycle (`Pending` → `Confirmed` → `Completed`/`Cancelled`/`Declined`), local notifications | `05-pickups.png` | `flutter analyze`, `flutter test` |
| **M6 — Ratings & Profile** | Rate Seller flow (1–5 stars, duplicate prevention), Seller Profile with average rating/review count, demo user switcher | `06-profile-ratings.png` | `flutter analyze`, `flutter test` |

---

## 7. Risks & Open Questions
- **Web SQLite compatibility:** `sqflite` primarily targets mobile (Android/iOS). For Chrome previews (`flutter run -d chrome`), `LocalSqliteRepository` should gracefully use an in-memory store behind `SpareSwapRepository` (or `sqflite_common_ffi_web` if needed later).
- **Local image persistence on Web:** Picked web images use object URLs/bytes rather than permanent filesystem paths.
- **Notifications on Web/Desktop:** `flutter_local_notifications` should be guarded with platform checks so web previews run cleanly without runtime exceptions.
- **Large build artifacts:** Release `.apk` and `.aab` files will be placed in `apk/` at Step 5 and **not** committed unless explicitly requested.
