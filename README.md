# YASEEN AC Manager

Flutter Android app source for YASEEN Refrigeration & AC Works.

## Included
- Local SQLite database (customers, service jobs, expenses, inventory)
- Owner PIN screen (first-run demo PIN: `1234`; change it in Settings)
- Device biometric authentication attempt
- Dashboard totals, customer records, service jobs, expenses and inventory
- Basic PDF report export/print
- PKR currency display

## Build
Requires Flutter SDK and Android SDK. From this folder run:

```bash
flutter create . --platforms=android
flutter pub get
flutter run
flutter build apk --release
```

## Important limitations
This is a functional starter source, not yet a production-certified release. Google Drive OAuth backup/restore, full Urdu localization and RTL layout, invoice/receipt PDFs, WhatsApp sharing, stock movement history, advanced ledgers, automated tests and security hardening still require implementation and testing. First-run PIN `1234` is a demo default and must be changed before real business use. Biometric support depends on Android device configuration and native permissions.
