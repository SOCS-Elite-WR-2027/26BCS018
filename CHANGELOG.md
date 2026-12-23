# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [fbbd291] - 2026-12-23 14:25:18 IST

- **Progression**: `e000401` --> `ef7e55a` --> `fbbd291`
- **Old Commit Hash**: `e000401`
- **New Commit Hash**: `fbbd291`
- **Timestamp (IST)**: `2026-12-23 14:25:18 IST`
- **Commit Message**: `Vehicle profiles`

### Progression Summary
Added `VehicleProfile` model (`lib/models/vehicle_profile.dart`) with `car`/`bike`, `make`, `model`, and nullable `year`, `variant`, `engineDetails`, and `trim` fields displayed as `Unknown` when omitted.
Implemented `VehicleProfilesScreen` (`lib/screens/vehicle_profiles_screen.dart`) supporting saved vehicles, Set Active, Remove, and an Add Vehicle form with a `Year unknown` checkbox and optional fields.
Wired `ProfileScreen` (`lib/screens/profile_screen.dart`) with a **Saved Vehicle Profiles** navigation tile.
Added a widget test in `test/widget_test.dart` confirming unknown optional fields are never guessed; `flutter analyze` passed with 0 errors and all 8 tests passed.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-23__14-00-05.log` (56 bytes) remains the newest session log file in `setup/keylogger/Windows/logs/`.
Preceding logs from this session include `2026-12-23__13-00-09.log` (510 bytes) and `2026-12-23__12-17-09.log` (3.0 KB).
No new keylogger log entries were written during this vehicle profiles commit.
All 4 committed files are clean Dart source and test files with no secrets or build artifacts.

---

## [e000401] - 2026-12-23 14:20:30 IST

- **Progression**: `5f13c3a` --> `28b202e` --> `e000401`
- **Old Commit Hash**: `5f13c3a`
- **New Commit Hash**: `e000401`
- **Timestamp (IST)**: `2026-12-23 14:20:30 IST`
- **Commit Message**: `Local database`

### Progression Summary
Added `DatabaseSchema` (`lib/services/database_schema.dart`) defining SQLite tables with `PRAGMA foreign_keys = ON;`, foreign keys, `UNIQUE`, and `CHECK` constraints for `users`, `vehicles`, `listings`, `fitment`, `photos`, `pickup_requests`, and `reviews`, plus versioned `v1 -> v2` migrations.
Implemented `LocalDatabase` (`lib/services/local_database.dart`) enforcing referential integrity, `ON DELETE CASCADE`/`RESTRICT`, `migrate()`, and JSON snapshot persistence (`exportSnapshot()` / `fromSnapshot()`).
Added `test/local_database_test.dart` verifying table DDL, migrations, constraint rejections, and persistence round-trips.
`flutter analyze` reported 0 errors and all 7 unit/widget tests passed.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-23__14-00-05.log` (56 bytes) remains the newest session log file in `setup/keylogger/Windows/logs/`.
Preceding logs from this session include `2026-12-23__13-00-09.log` (510 bytes) and `2026-12-23__12-17-09.log` (3.0 KB).
No new keylogger log entries were written during this local database commit.
All 3 committed files are clean Dart source and test files with no secrets or build artifacts.

---

## [5f13c3a] - 2026-12-23 14:14:57 IST

- **Progression**: `c6f9f26` --> `6094935` --> `5f13c3a`
- **Old Commit Hash**: `c6f9f26`
- **New Commit Hash**: `5f13c3a`
- **Timestamp (IST)**: `2026-12-23 14:14:57 IST`
- **Commit Message**: `Navigation and screens`

### Progression Summary
Added reusable async UI state components (`LoadingStateView`, `OfflineStateView`, `ErrorStateView`, and `UiStatePreviewBar`) in `lib/widgets/async_state_view.dart`.
Implemented `SavedPartsScreen`, `PickupRequestsScreen`, and `ProfileScreen` covering bookmarked parts, pickup status cards, local member summary, and dark theme toggle.
Updated `lib/app.dart` bottom `NavigationBar` to navigate across all 5 tabs: **Explore**, **Saved**, **My Listings**, **Pickups**, and **Profile**.
Added a widget test in `test/widget_test.dart` exercising all tabs and `Loading` / `Empty` / `Offline` / `Error` states; `flutter analyze` passed with 0 errors and all 5 tests passed.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-23__14-00-05.log` (56 bytes) remains the newest session log file in `setup/keylogger/Windows/logs/`.
Preceding logs from this session include `2026-12-23__13-00-09.log` (510 bytes) and `2026-12-23__12-17-09.log` (3.0 KB).
No new keylogger log entries were written during this navigation and screens commit.
All 6 committed files are clean Dart source and test files with no secrets or build artifacts.

---

## [c6f9f26] - 2026-12-23 14:05:48 IST

- **Progression**: `83e5fc1` --> `5d48fc7` --> `c6f9f26`
- **Old Commit Hash**: `83e5fc1`
- **New Commit Hash**: `c6f9f26`
- **Timestamp (IST)**: `2026-12-23 14:05:48 IST`
- **Commit Message**: `Seller interface`

### Progression Summary
Added `SellerListingDraft` model (`lib/models/seller_listing_draft.dart`) storing part details, vehicle fitment, INR price, condition, known defects, availability, photo labels, and draft state.
Built `SellerInterfaceScreen` and `SellerListingFormScreen` (`lib/screens/seller_interface_screen.dart`) with photo preview strip, guided listing form, Save Draft, Publish, Edit, and Delete actions.
Wired the **Sell** tab in `lib/app.dart` to `SellerInterfaceScreen` so sellers can manage drafts and published listings directly.
Added a widget test in `test/widget_test.dart` covering the seller workspace and draft creation; `flutter analyze` passed with 0 errors and all 4 tests passed.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-23__14-00-05.log` (56 bytes) is the newest session log file in `setup/keylogger/Windows/logs/`.
Preceding logs from this session include `2026-12-23__13-00-09.log` (510 bytes) and `2026-12-23__12-17-09.log` (3.0 KB).
The Windows keylogger has continued creating timestamped hourly logs alongside the development session.
All 4 committed files are clean Dart source and test files with no secrets or build artifacts.

---

## [83e5fc1] - 2026-12-23 12:43:18 IST

- **Progression**: `6fe1815` --> `b92a5b2` --> `83e5fc1`
- **Old Commit Hash**: `6fe1815`
- **New Commit Hash**: `83e5fc1`
- **Timestamp (IST)**: `2026-12-23 12:43:18 IST`
- **Commit Message**: `Listing details`

### Progression Summary
Added `ListingDetailScreen` (`lib/screens/listing_detail_screen.dart`) with a swipeable demo photo gallery, INR price, `ConditionBadge`, and seller rating card.
Clearly separated **Verified Information** (manufacturer part number, compatible models, category, pickup area) from **Seller Claims (Unverified)**.
Wired `MarketplaceDashboardScreen` cards to navigate directly to `ListingDetailScreen` and added a `Request Pickup` bottom action button.
Added a widget test in `test/widget_test.dart` covering the detail view; `flutter analyze` passed with 0 errors and all 3 tests passed.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-23__12-17-09.log` (96 bytes) remains the newest log file in `setup/keylogger/Windows/logs/`.
Earlier logs from this session include `2026-12-23__11-07-31.log` (6.4 KB) and `2026-12-23__10-58-09.log` (382 bytes).
No new keylogger log entries were added during this listing details commit.
All 3 committed files are clean Dart source and test files with no secrets or build artifacts.

---

## [6fe1815] - 2026-12-23 12:38:54 IST

- **Progression**: `31a3efc` --> `b4de39c` --> `6fe1815`
- **Old Commit Hash**: `31a3efc`
- **New Commit Hash**: `6fe1815`
- **Timestamp (IST)**: `2026-12-23 12:38:54 IST`
- **Commit Message**: `Marketplace dashboard`

### Progression Summary
Added `DemoListing` model (`lib/models/demo_listing.dart`) and fictional car & bike seed data (`lib/repositories/demo_catalog.dart`) with part numbers, areas, and categories.
Built `MarketplaceDashboardScreen` (`lib/screens/marketplace_dashboard_screen.dart`) with part name/number search, vehicle selector, nearby-area chips, category chips, and recently listed parts.
Added clear Demo Mode labeling (`DEMO` badge in the app bar and fictional listings banner on the home screen).
Updated `lib/app.dart` with a 4-tab bottom `NavigationBar` (`Browse`, `Sell`, `Pickups`, `Profile`) and updated `test/widget_test.dart`; `flutter analyze` had 0 errors and all 2 tests passed.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-23__12-17-09.log` (96 bytes) remains the newest log file in `setup/keylogger/Windows/logs/`.
Earlier logs from this session include `2026-12-23__11-07-31.log` (6.4 KB) and `2026-12-23__10-58-09.log` (382 bytes).
No new keylogger entries were added during this dashboard implementation commit.
All 5 committed files are clean Dart source and test files with no secrets or build artifacts.

---

## [31a3efc] - 2026-12-23 12:34:27 IST

- **Progression**: `7b40cae` --> `1370378` --> `31a3efc`
- **Old Commit Hash**: `7b40cae`
- **New Commit Hash**: `31a3efc`
- **Timestamp (IST)**: `2026-12-23 12:34:27 IST`
- **Commit Message**: `Design system`

### Progression Summary
Scaffolded the `spareswap` Flutter project inside `Source-Code/` for Android and Web (`flutter create --org com.example --platforms=android,web`).
Added an accessible Material 3 design system in `lib/theme/app_theme.dart` with consistent light and dark themes, tabular figures, and `48dp` minimum touch targets.
Implemented `CurrencyFormatter` for INR pricing and reusable widgets: `ListingCard`, `ConditionBadge`, `RatingStars`, `PickupStatusChip`, and `EmptyStateView`.
Added a preview screen in `lib/app.dart` and updated `test/widget_test.dart`; `flutter analyze` passed with 0 errors and all 2 unit/widget tests passed.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-23__12-17-09.log` (96 bytes) remains the newest log file in `setup/keylogger/Windows/logs/`.
Earlier logs from this session include `2026-12-23__11-07-31.log` (6.4 KB) and `2026-12-23__10-58-09.log` (382 bytes).
No new keylogger log entries were written during this automated scaffold and design system commit.
All 41 committed files are clean Flutter source and configuration files with no secrets or `local.properties`.

---

## [7b40cae] - 2026-12-23 12:27:58 IST

- **Progression**: `cd838d1` --> `0d4daae` --> `7b40cae`
- **Old Commit Hash**: `cd838d1`
- **New Commit Hash**: `7b40cae`
- **Timestamp (IST)**: `2026-12-23 12:27:58 IST`
- **Commit Message**: `plannning and setup`

### Progression Summary
Added `IMPLEMENTATION_PLAN.md` defining the SpareSwap local marketplace demo architecture and Flutter/Dart milestone plan (M1–M6).
Documented the folder-by-folder structure (`screens/`, `widgets/`, `models/`, `repositories/`, `services/`, `theme/`) and offline-first `SpareSwapRepository` interface.
Defined domain models (`User`, `Vehicle`, `Part`, `FitmentRecord`, `Listing`, `PickupRequest`, `Review`) with stable UUID v4 IDs and validation rules.
Listed free, compatible packages (`image_picker`, `sqflite`, `path`, `flutter_local_notifications`, `uuid`, `intl`) and environment verification notes.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-23__12-17-09.log` (96 bytes) is the newest session log file in the logs directory.
The preceding log, `2026-12-23__11-07-31.log` (6.4 KB), continued recording session activity earlier on 2026-12-23.
Both logs sit alongside `2026-12-23__10-58-09.log` (382 bytes) and `.gitkeep` in `setup/keylogger/Windows/logs/`.
No app source files were modified in this planning checkpoint.

---

## [cd838d1] - 2026-12-23 11:46:55 IST

- **Progression**: `0bc95d4` --> `cd838d1`
- **Old Commit Hash**: `0bc95d4`
- **New Commit Hash**: `cd838d1`
- **Timestamp (IST)**: `2026-12-23 11:46:55 IST`
- **Commit Message**: `repositary analysis`

### Progression Summary
Moved the `commit-progression-changelog-builder` skill files from `setup/.agents/skills/` to the root `.agents/skills/` directory.
Updated `opencode.json` so its `skills` path points to `./.agents/skills`, matching the actual location of the skill.
Added the compiled Windows keylogger executable `setup/keylogger/Windows/klog_logger.exe` (66,485 bytes).
No application source files were modified in this baseline audit and wiring commit.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-23__11-07-31.log` (5.9 KB) is the newest log file in the logs directory.
It primarily records Google Chrome activity around GitHub authentication, Git Credential Manager confirmation, and email verification.
An earlier session log, `2026-12-23__10-58-09.log` (382 bytes), is also present alongside `.gitkeep`.
The keylogger is actively capturing window-stamped session logs prior to this commit.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
