# Stockroom mobile app

Flutter app for the Shop Inventory API. The app includes owner sign-in, a daily overview, product search and editing, stock adjustments and history, checkout, purchase receiving, expenses, and category management.

## Connect to the backend

Start the NestJS backend and PostgreSQL database first. Then from this directory:

```sh
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1 --dart-define=CURRENCY_CODE=ETB
```

Use the API address reachable from the device:

- Android emulator: `http://10.0.2.2:3000/api/v1` (default)
- iOS simulator: `http://127.0.0.1:3000/api/v1`
- Physical phone: `http://<computer-LAN-IP>:3000/api/v1` with the phone and computer on the same network

The app defaults to Ethiopian birr (`ETB`). Set `CURRENCY_CODE` only if you need to override it. For production, serve the API over HTTPS and pass its HTTPS URL through `API_BASE_URL`. The generated mobile project permits HTTP during local development.

An owner can create a shop from the sign-in screen; each new shop starts with a free trial. The owner can add sales staff from **More → Sales staff access**. Shop data is isolated by the authenticated shop membership. Sales staff can record sales and view sales reports; owner-only inventory, purchasing, expenses, and profit information are hidden and blocked by the API. Passwords are sent only to the backend over the configured connection. The bearer token is stored in Android Keystore encrypted storage or the iOS Keychain.

Owners can open **More → Subscription** to see plan status, available durations, and manual payment requests. Plans appear after a superadmin configures their receiving instructions and activates them. To provision a platform admin, set `is_super_admin = true` for a trusted existing user in PostgreSQL, then have that user sign in again. The admin can configure plans and approve/reject submitted transaction references. Payment credentials such as PINs, passwords, and card details are not requested or stored.

## Build

```sh
flutter build apk --release --dart-define=API_BASE_URL=https://api.example.com/api/v1 --dart-define=CURRENCY_CODE=ETB
```

For iOS, build on macOS with Xcode using `flutter build ios --release` and the production API URL. Configure app signing before distributing either build.
