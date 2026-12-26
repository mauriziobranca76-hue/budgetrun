# BudgetRun

App per il monitoraggio delle spese mensili, per PC (Linux) e Android, con sincronizzazione su Google Drive.

- Mese di competenza personalizzabile (es. dal 26 al 25).
- Più conti e giroconti, budget per categoria, report, movimenti ricorrenti, import CSV.
- Database SQLite locale (Drift); sync riga per riga su Google Drive (`appDataFolder`, permesso `drive.appdata`).

## Configurazione locale (non versionata)

- `google-oauth.json`: ID client desktop (vedi `google-oauth.example.json`).
- `android/key.properties` + `~/Android/budgetrun-release.jks`: firma dell'APK di rilascio.
- `google-oauth.local.properties`: promemoria degli ID client Google Cloud (desktop, Android rilascio/debug).

## Comandi

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # dopo modifiche a lib/data/database.dart
flutter test
flutter run -d linux --dart-define-from-file=google-oauth.json
flutter build apk --release --dart-define-from-file=google-oauth.json
```

Pagine pubbliche per Google (home e privacy): cartella `docs/` su GitHub Pages.
