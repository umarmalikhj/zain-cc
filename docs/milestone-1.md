# Milestone 1: foundation

## Implemented

- Android project, application ID `com.zainelectricals.app`.
- Material 3 light and dark themes with the brand blue `#0064C5` and near-white
  `#FEFFFF`. The theme choice (system, light, dark) is saved on the device.
- Bottom navigation with go_router: Home, Products, Quotes, More. Home,
  Products and Quotes are placeholders that say they are not built.
- Riverpod for state and dependency injection.
- Drift/SQLite database with one table, `local_state`.
- `Result` and `AppFailure` types, and `Money` and `Quantity` value types.
- Development, testing and production environments.
- A backend interface with an "unconfigured" implementation.
- Lint rules, automated tests and a GitHub Actions workflow.

## Architecture

```
lib/
  main.dart   chooses the environment and starts the provider scope
  app/        router, navigation shell, theme
  core/       environment, errors, money, quantity, database, backend boundary
  shared/     widgets used by several features
  features/   one folder per feature, split into data, domain, presentation
```

Screens read state through providers. Features reach storage through repository
interfaces in `domain/`, implemented in `data/`. Feature code must not depend on
a Firebase SDK directly. Firestore will be the operational source of truth; the
local database holds caches, settings and unsent drafts.

## Key design decisions

- **Flutter 3.50.4 with `material_ui`.** Flutter 3.50 deprecates the Material
  library bundled with the SDK, so the app imports the standalone package.
- **Expected failures are values.** Repositories return `Result<T>` rather than
  throwing. Programming errors still throw.
- **Money and quantities are integers** (paise and thousandths). Line totals
  round half up.
- **Environments are chosen at build time** with
  `--dart-define=APP_ENV=development|testing|production`. Debug builds default
  to `development`; release builds fail unless it is set. Unknown names are
  rejected. Each environment has its own database file: `zain_development`,
  `zain_testing` and `zain`.
- **Migrations must never drop draft tables**, once those exist. Cached data may
  be rebuilt.
- **Generated code** (`*.g.dart`) is not committed.

## Current limitations

- The app has not been launched on a device or emulator. Widget tests run it in
  a test harness.
- There is no release signing; the release build type still uses debug keys.
  CI keeps only the debug APK.
- All environments share one application ID, so they cannot be installed side by
  side. Android flavours are deferred until separate Firebase projects exist.
- The environment tests check the database name chosen, not the file that
  SQLite creates on a device.
- The deny-all rules in `firebase/` have not been tested with the emulator or
  deployed.
- The launcher icon is Flutter's default and the brand mark is plain text,
  pending the official logo.

## Deferred to later milestones

- Authentication, staff accounts, roles and permissions.
- Firestore collections, Cloud Functions, Cloud Storage and App Check.
- Google Sheets synchronisation and catalogue import or publication.
- Catalogue browsing, search and offline catalogue cache.
- Inventory, stock movements and confirmed sales. The Stock tab arrives with
  permissions.
- Customers, quotations, local drafts and their synchronisation.
- PDF export and sharing.
- Dashboards.

## Build and verify

Needs Flutter 3.50.4, the Android SDK and Java 17. Run in this order, because
the format check is meant for committed sources, before code is generated:

```sh
flutter pub get --enforce-lockfile
dart format --set-exit-if-changed .
dart run build_runner build
flutter analyze
flutter test
flutter test test/app/environment_injection_test.dart --dart-define=APP_ENV=testing
flutter test test/app/environment_injection_test.dart --dart-define=APP_ENV=production
flutter build apk --debug --dart-define=APP_ENV=development
flutter build apk --release --dart-define=APP_ENV=production
```

The APK is written to `build/app/outputs/flutter-apk/app-debug.apk`. GitHub
Actions runs these steps on every push and keeps the APK for 30 days.
