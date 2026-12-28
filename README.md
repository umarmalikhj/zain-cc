# Zain Electricals (Version 2)

Android inventory and quotation app for a family electrical retail business.

**Status:** Milestone 1 (foundation). No business features yet. See
[docs/milestone-1.md](docs/milestone-1.md).

## Run

Needs Flutter 3.50.4 (the version pinned in
[CI](.github/workflows/ci.yml)), the Android SDK and Java 17.

```sh
flutter pub get
dart run build_runner build
flutter run --dart-define=APP_ENV=development
```

`APP_ENV` is `development`, `testing` or `production`. Debug builds default to
`development`. Release builds fail unless it is set.

## Check

```sh
dart format --set-exit-if-changed .   # before build_runner
dart run build_runner build
flutter analyze
flutter test
flutter build apk --debug
```

To see the screens with invented sample content, add
`--dart-define=DEMO_DATA=true`. It works only in non-release development
builds. The APK built by CI has it switched on.

GitHub Actions runs these on every push and keeps the debug APK for 30 days.

## Layout

```
lib/
  main.dart
  app/        router, navigation shell, theme
  core/       environment, errors, money, quantity, database, backend boundary
  shared/     widgets used by several features
  features/   one folder per feature, split into data, domain, presentation
test/
android/
firebase/     deny-all security rules, not deployed
```
