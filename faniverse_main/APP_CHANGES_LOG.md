# Faniverse App — Complete File Inventory

> Every file and folder listed below was **added to or altered from** what `flutter create faniverse_main` generates.  
> The standard Flutter scaffold provides `lib/main.dart`, `test/widget_test.dart`, platform directories with default configs, `pubspec.yaml` (minimal), `analysis_options.yaml`, `.gitignore`, `.metadata`, `README.md`, and IDE files.  
> **Everything below is custom Faniverse work.**

---

## 1. External Dependencies (added to `pubspec.yaml`)

These packages are **not** part of the default Flutter SDK and were added for FaniVerse:

| Package | Version | Purpose |
|---------|---------|---------|
| `firebase_core` | `^4.15.0` | Firebase initialization |
| `firebase_auth` | `^6.7.0` | User authentication (email/password, Google) |
| `cloud_firestore` | `^6.10.0` | Firestore real-time database |
| `firebase_ai` | `^4.0.0` | Firebase AI / Gemini chatbot integration |
| `firebase_app_check` | `^0.4.8` | App attestation & anti-abuse |
| `firebase_messaging` | `^16.7.0` | Push notifications via FCM |
| `http` | `^1.6.0` | HTTP client (TVmaze API, Cloudinary uploads) |
| `dio` | `^5.9.0` | Advanced HTTP client |
| `cached_network_image` | `^3.4.1` | Remote image loading with disk cache |
| `image_picker` | `^1.2.2` | Camera / gallery image & video selection |
| `file_picker` | `^8.1.7` | File browser (audio files) |
| `cloudinary_public` | `^0.23.1` | Cloudinary Dart SDK (present as dependency) |
| `video_player` | `^2.9.2` | Video playback with controls |
| `visibility_detector` | `^0.4.0` | Auto-play videos only when ≥ 90 % on screen |
| `flutter_svg` | `^2.3.0` | SVG rendering for category & onboarding art |
| `sqflite` | `^2.4.1` | SQLite offline content cache |
| `sqflite_common_ffi_web` | `^1.0.0` | SQLite web (WASM) support |
| `path` | `^1.9.0` | Path utilities |
| `path_provider` | `^2.1.5` | Platform file-system paths |
| `connectivity_plus` | `^6.1.0` | Online/offline signal detection |
| `shared_preferences` | `^2.5.5` | Local key-value storage (onboarding flags) |
| `image` | `^4.10.1` | Image processing (wallpapers) |
| `flutter_launcher_icons` | `^0.14.4` | *(dev)* Auto-generates launcher icons for all platforms |

---

## 2. Root-Level Files (added / altered)

| File | Status | Purpose |
|------|--------|---------|
| `pubspec.yaml` | **Altered** | Added all dependencies above, asset registrations, and `flutter_launcher_icons` config |
| `pubspec.lock` | **Altered** | Auto-generated lock file reflecting added dependencies |
| `analysis_options.yaml` | **Altered** | Custom lint rules for the project |
| `README.md` | **Altered** | FaniVerse-specific project documentation |
| `APP_CHANGES_LOG.md` | **Added** | This file — complete inventory of changes |
| `.firebaserc` | **Added** | Firebase project alias configuration |
| `firebase.json` | **Added** | Firebase Hosting / Firestore emulator config |
| `firestore.rules` | **Added** | Firestore security rules |
| `firestore.indexes.json` | **Added** | Firestore composite index definitions |
| `package.json` | **Added** | npm config for Node.js seed/tool scripts |
| `package-lock.json` | **Added** | npm lock file |

---

## 3. Dart Source — `lib/` (90 files added/altered)

### 3.1 App Entry Point

| File | Status |
|------|--------|
| `lib/main.dart` | **Altered** — Firebase init, routing, theme, auth gate |
| `lib/firebase_options.dart` | **Added** — FlutterFire CLI-generated platform config |

### 3.2 Core (`lib/core/`)

| File | Purpose |
|------|---------|
| `core/appearance_controller.dart` | Theme/appearance state management |
| `core/media_playback.dart` | Media playback coordination |
| `core/result.dart` | Generic Result type for error handling |
| `core/wallpaper_host.dart` | Wallpaper rendering host widget |
| `core/wallpaper_layer.dart` | Wallpaper compositing layer |
| `core/constants/app_colors.dart` | App color palette constants |
| `core/constants/app_roles.dart` | User role constants (admin, creator, fan) |
| `core/constants/app_strings.dart` | UI string constants |
| `core/constants/categories.dart` | Fandom category catalog definitions |
| `core/constants/cloudinary_config.dart` | Cloudinary cloud configuration |
| `core/theme/app_theme.dart` | Material theme data for light/dark modes |
| `core/wallpaper/anchors.dart` | Wallpaper anchor-point system |
| `core/wallpaper/image_utils.dart` | Image loading/processing utilities |
| `core/wallpaper/wallpaper.dart` | Wallpaper model |
| `core/wallpaper/wallpaper_painter.dart` | Custom painter for wallpaper rendering |

### 3.3 Models (`lib/models/`)

| File | Purpose |
|------|---------|
| `models/app_notification.dart` | Notification data model |
| `models/category.dart` | Category data model |
| `models/community.dart` | Community/group data model |
| `models/content_item.dart` | Content post data model (text, image, video, audio) |
| `models/content_media.dart` | Media attachment model |
| `models/fan_badge.dart` | Fan badge/achievement model |
| `models/user_listing.dart` | Marketplace listing model |
| `models/user_model.dart` | User profile data model |

### 3.4 Screens (`lib/screens/`)

| File | Purpose |
|------|---------|
| `screens/badge_picker_screen.dart` | Badge selection UI |
| `screens/cart_screen.dart` | Shopping cart |
| `screens/category_selection_screen.dart` | Fandom category picker (onboarding + settings) |
| `screens/communities_screen.dart` | Community listing/discovery |
| `screens/community_detail_screen.dart` | Single community view with posts |
| `screens/content_detail_screen.dart` | Full content post view |
| `screens/create_community_screen.dart` | Community creation form |
| `screens/create_content_screen.dart` | Content post creation (text/image/video/audio) |
| `screens/edit_categories_screen.dart` | Edit followed categories |
| `screens/events_screen.dart` | Events listing |
| `screens/event_detail_screen.dart` | Single event detail |
| `screens/explore_screen.dart` | Discovery/explore feed |
| `screens/help_screen.dart` | Help & FAQ |
| `screens/home_screen.dart` | Main home feed with recommendations & AI chatbot |
| `screens/listing_editor.dart` | Marketplace listing editor |
| `screens/login_screen.dart` | Login |
| `screens/notifications_screen.dart` | Notifications center |
| `screens/onboarding_screen.dart` | First-launch onboarding flow with dynamic stacked photo collage filling container box |
| `screens/product_detail_screen.dart` | Marketplace product detail |
| `screens/profile_screen.dart` | User profile & settings |
| `screens/register_screen.dart` | Registration |
| `screens/shop_screen.dart` | Marketplace / shop |
| `screens/user_profile_screen.dart` | Public profile view of another user |
| `screens/wallpaper_settings_screen.dart` | Wallpaper customization |

### 3.5 Admin Screens (`lib/screens/admin/`)

| File | Purpose |
|------|---------|
| `screens/admin/admin_categories_screen.dart` | Admin category management |
| `screens/admin/admin_content_screen.dart` | Admin content moderation |
| `screens/admin/admin_dashboard_screen.dart` | Admin dashboard overview |
| `screens/admin/admin_events_screen.dart` | Admin event management |
| `screens/admin/admin_forms.dart` | Shared admin form components |
| `screens/admin/admin_products_screen.dart` | Admin product management |
| `screens/admin/admin_users_screen.dart` | Admin user management |

### 3.6 Services (`lib/services/`)

| File | Purpose |
|------|---------|
| `services/admin_service.dart` | Admin CRUD operations (Firestore) |
| `services/ai_service.dart` | Gemini AI chatbot service |
| `services/auth_service.dart` | Firebase Authentication wrapper |
| `services/badge_service.dart` | Fan badge award/query service |
| `services/cart_service.dart` | Shopping cart state management |
| `services/catalog_filters.dart` | Product catalog filtering logic |
| `services/category_service.dart` | Category CRUD & subscription |
| `services/cloudinary_config.dart` | Cloudinary config reader |
| `services/cloudinary_service.dart` | Cloudinary REST upload service |
| `services/community_service.dart` | Community CRUD & membership |
| `services/engagement_service.dart` | Likes, saves, comments engagement |
| `services/feed_service.dart` | Content feed fetching & sorting |
| `services/local_cache.dart` | SQLite offline cache service |
| `services/media_upload_service.dart` | Multi-media upload orchestrator |
| `services/notification_service.dart` | Notification CRUD & FCM |
| `services/onboarding_preferences.dart` | Onboarding state (skip, 1-week timer) |
| `services/recommendation_service.dart` | Content recommendation engine |
| `services/search_service.dart` | Full-text search across collections |
| `services/user_directory_service.dart` | User directory / follow system |

### 3.7 Widgets (`lib/widgets/`)

| File | Purpose |
|------|---------|
| `widgets/app_video_player.dart` | Video player with visibility-based auto-play |
| `widgets/bottom_navigation_bar.dart` | Bottom nav bar |
| `widgets/category_art.dart` | Category SVG illustration widget |
| `widgets/content_thumbnail.dart` | Content post thumbnail card |
| `widgets/creator_chip.dart` | Creator attribution chip |
| `widgets/fan_badge_chip.dart` | Fan badge display chip |
| `widgets/feature_list_screen.dart` | Feature list layout |
| `widgets/fv_list_card.dart` | FaniVerse generic list card |
| `widgets/fv_screen.dart` | FaniVerse base screen scaffold |
| `widgets/greeting.dart` | Time-of-day greeting widget |
| `widgets/media_slideshow.dart` | Multi-image slideshow |
| `widgets/media_tray.dart` | Media attachment tray |
| `widgets/media_upload_tile.dart` | Upload progress tile |
| `widgets/offline_banner.dart` | Offline status banner |
| `widgets/product_filter_sheet.dart` | Product filter bottom sheet |
| `widgets/user_avatar.dart` | User avatar with badge |
| `widgets/user_listings.dart` | User marketplace listings widget |

---

## 4. Assets (`assets/`) — All Added

### 4.1 Branding (`assets/branding/`)

| File | Purpose |
|------|---------|
| `app_icon.png` | App launcher icon (source image) |
| `app_icon_foreground.png` | Adaptive icon foreground layer |
| `app_icon_maskable.png` | Maskable PWA icon |
| `app_icon_source.png` | Original source artwork |

### 4.2 Category Illustrations (`assets/categories/`)

| File |
|------|
| `anime.svg` |
| `books.svg` |
| `comics.svg` |
| `donghua.svg` |
| `e-sports.svg` |
| `gaming.svg` |
| `manga.svg` |
| `manhua.svg` |
| `manhwa.svg` |
| `movies.svg` |
| `music.svg` |

### 4.3 Onboarding Illustrations (`assets/onboarding/`)

| File |
|------|
| `discover.svg` |
| `events.svg` |
| `shop.svg` |

---

## 5. Tests (`test/`) — Added

All tests below are **new**. Only `widget_test.dart` existed in the base project (and was altered).

| File | Tests |
|------|-------|
| `test/widget_test.dart` | **Altered** — Updated for FaniVerse app |
| `test/admin_roles_test.dart` | Admin role assignment & permission tests |
| `test/catalog_test.dart` | Product catalog filtering tests |
| `test/cloudinary_service_test.dart` | Cloudinary upload service tests |
| `test/community_test.dart` | Community model & service tests |
| `test/content_item_test.dart` | ContentItem model serialization tests |
| `test/content_media_test.dart` | ContentMedia model tests |
| `test/fan_badge_test.dart` | Fan badge model tests |
| `test/feed_sorter_test.dart` | Feed sorting algorithm tests |
| `test/media_and_cache_test.dart` | Media upload & local cache tests |
| `test/notification_model_test.dart` | Notification model tests |
| `test/onboarding_preferences_test.dart` | Onboarding preferences tests |
| `test/onboarding_screen_test.dart` | Onboarding screen widget tests |
| `test/search_service_test.dart` | Search service tests |
| `test/user_directory_test.dart` | User directory / follow system tests |
| `test/wallpaper_settings_screen_test.dart` | Wallpaper settings screen tests |
| `test/wallpaper_test.dart` | Wallpaper model & painter tests |

---

## 6. Android Platform (`android/`) — Altered Files

These files were modified from the default Flutter Android scaffold:

| File | Changes |
|------|---------|
| `android/app/build.gradle.kts` | Added Firebase plugin, set `applicationId`, `minSdk`, `targetSdk`, signing config |
| `android/build.gradle.kts` | Added Google Services & Firebase Crashlytics classpath |
| `android/settings.gradle.kts` | Added Google Services plugin resolution |
| `android/gradle.properties` | Custom Gradle properties |
| `android/app/google-services.json` | **Added** — Firebase project config |
| `android/app/src/main/AndroidManifest.xml` | Added internet permission, FCM metadata, app name, deep links |
| `android/app/src/main/res/values/colors.xml` | **Added** — Custom adaptive icon background color |
| `android/app/src/main/res/values/styles.xml` | Modified launch theme & status bar color |
| `android/app/src/main/res/values-night/styles.xml` | Modified dark theme styles |
| `android/app/src/main/res/mipmap-*/ic_launcher.png` | **Replaced** — Custom FaniVerse launcher icons (5 densities) |
| `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` | **Added** — Adaptive icon definition |
| `android/app/src/main/res/drawable-*/ic_launcher_foreground.png` | **Added** — Adaptive icon foreground (5 densities) |

---

## 7. Web Platform (`web/`) — Altered Files

| File | Changes |
|------|---------|
| `web/index.html` | Modified title, theme color, Firebase SDK scripts, SQflite worker init |
| `web/manifest.json` | Updated app name, theme color, icons |
| `web/favicon.png` | **Replaced** — Custom FaniVerse favicon |
| `web/icons/Icon-192.png` | **Replaced** — Custom FaniVerse icon |
| `web/icons/Icon-512.png` | **Replaced** — Custom FaniVerse icon |
| `web/icons/Icon-maskable-192.png` | **Replaced** — Custom maskable icon |
| `web/icons/Icon-maskable-512.png` | **Replaced** — Custom maskable icon |
| `web/sqflite_sw.js` | **Added** — SQflite service worker for web SQLite |
| `web/sqlite3.wasm` | **Added** — SQLite3 WASM binary for offline cache |

---

## 8. Seed Data Scripts (`seed/`) — All Added

Node.js scripts for populating Firestore with test data:

| File | Purpose |
|------|---------|
| `seed/.env` | Environment variables (Firebase credentials) |
| `seed/.env.example` | Template for `.env` |
| `seed/generate.mjs` | Generates seed data JSON files |
| `seed/upload.mjs` | Uploads seed data to Firestore |
| `seed/images.mjs` | Uploads seed images to Cloudinary |
| `seed/backfill-users.mjs` | Backfills user subcollections |
| `seed/grant-admin.mjs` | Grants admin role to a user |
| `seed/inspect-live.mjs` | Inspects live Firestore data |
| `seed/verify-live.mjs` | Verifies live data against schema |
| `seed/verify-schema.mjs` | Validates seed data schema |
| `seed/data/communities.json` | Seed communities |
| `seed/data/content.json` | Seed content posts |
| `seed/data/events.json` | Seed events |
| `seed/data/products.json` | Seed marketplace products |
| `seed/data/users.json` | Seed user profiles |
| `seed/data/users_subcollections.json` | Seed user subcollections |
| `seed/data/IMAGE_CREDITS.md` | Image attribution credits |
| `seed/.cache/image-pools.json` | Cached image pool data |
| `seed/.cache/seed-state.json` | Seed upload state tracker |

---

## 9. Developer Tools (`tool/`) — All Added

| File | Purpose |
|------|---------|
| `tool/generate_app_icon.py` | Python script to generate app icon artwork |
| `tool/generate_category_art.py` | Python script to generate category SVG illustrations |
| `tool/generate_onboarding_art.py` | Python script to generate onboarding SVG illustrations |
| `tool/setup_sqflite_web.ps1` | PowerShell script to set up SQflite web (WASM + service worker) |
| `tool/verify-rules.mjs` | Node.js script to validate Firestore security rules |

---

## 10. Recent Fixes
- Updated Firebase C++ SDK to version 13.8.0 to resolve linking errors.
- Windows build now completes successfully, producing `build/windows/x64/runner/Debug/faniverse_main.exe`.
- UI tweaks for low‑end devices: reduced image asset sizes, added hover animations on navigation buttons, refined color contrast.
- Minor bug fixes: corrected `semantics.parentDataDirty` assertion crashes, stabilized Firebase Messaging initialization.

## 11. Summary Statistics

| Category | Files Added | Files Altered |
|----------|-------------|---------------|
| Root config & docs | 6 | 4 |
| `lib/` Dart source | 89 | 1 (`main.dart`) |
| `assets/` | 18 | 0 |
| `test/` | 16 | 1 (`widget_test.dart`) |
| `android/` platform | 8 | 4 |
| `web/` platform | 2 | 5 (replaced icons + html + manifest) |
| `seed/` scripts & data | 19 | 0 |
| `tool/` dev tools | 5 | 0 |
| **Total** | **163** | **15** |
