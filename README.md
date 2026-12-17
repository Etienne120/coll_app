# Collegio App

Collegio is a Flutter app with a Node.js and Express backend for managing student records.

## Run locally

Start MySQL with the `collegio_db` database available. In a PowerShell terminal
at the repository root, start the API and leave it running:

```powershell
npm.cmd --prefix backend install
npm.cmd run start:backend
```

In a second terminal, start the Flutter web app:

```powershell
cd collegio_mobile
flutter pub get
flutter run -d chrome
```

The app connects to the API at `http://127.0.0.1:5000` by default. Keep the
backend terminal open while using the app, and reload Flutter after changing
the API configuration. After account creation succeeds, it signs you in and
opens the student screen automatically.

## Vercel web deployment

Vercel builds the Flutter web app from the repository root using the pinned
Flutter SDK version. Set `API_BASE_URL` in Vercel to the deployed backend
origin (for example, `https://api.example.com`) before enabling account access.
