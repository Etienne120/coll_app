# Collegio App

Collegio is a Flutter app with a Node.js and Express backend for managing student records.

## Backend

Start MySQL with the `collegio_db` database available, then run:

```powershell
cd backend
npm install
npm start
```

## Mobile app

```powershell
cd mobile\collegio_mobile
flutter pub get
flutter run
```

## Vercel web deployment

Vercel builds the Flutter web app from the repository root using the pinned
Flutter SDK version. Set `API_BASE_URL` in Vercel to the deployed backend
origin (for example, `https://api.example.com`) before enabling account access.
