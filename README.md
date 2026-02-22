# Ipg-Tracker

Hybrid GPS & IP Location Tracker - A Flutter application for real-time family location sharing.

## Features

- **Dual Tracking Mode**: GPS (primary) with IP-based fallback
- **Real-time Location Sharing**: Firebase backend for instant sync
- **Manual Lookup**: Search by IP address or GPS coordinates
- **Privacy First**: Transparent tracking with kill switch
- **Background Tracking**: Works when app is minimized

## Setup Instructions

### 1. Firebase Configuration (Spark Plan - Free)

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create a new project (select Spark Plan - no credit card required)
3. Enable Authentication (Email/Password and Phone)
4. Create Cloud Firestore database
5. Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
6. Place them in:
   - Android: `android/app/google-services.json`
   - iOS: `ios/Runner/GoogleService-Info.plist`
7. Update `lib/firebase_options.dart` with your Firebase configuration

### 2. MapTiler Configuration (Free Tier)

1. Sign up at [MapTiler](https://www.maptiler.com)
2. Get your free API key (250,000 requests/month)
3. Replace `YOUR_MAPTILER_KEY` in `lib/screens/map_screen.dart`

### 3. Install Dependencies

```bash
flutter pub get
cd ios && pod install
```

### 4. Run the App

```bash
flutter run
```

## Project Structure

```
ipg_tracker/
├── android/              # Android-specific configuration
├── ios/                  # iOS-specific configuration
├── lib/
│   ├── main.dart         # App entry point
│   ├── app.dart          # App routing logic
│   ├── firebase_options.dart  # Firebase configuration
│   ├── models/           # Data models
│   ├── services/         # Business logic
│   ├── screens/          # UI screens
│   ├── widgets/          # Reusable components
│   └── utils/            # Helper functions
├── assets/               # Static assets
└── pubspec.yaml          # Dependencies
```

## Permissions

The app requires the following permissions:
- **Location**: For GPS tracking
- **Background Location**: For tracking when app is closed
- **Notifications**: For background service status

## Privacy & Safety

- All location data is encrypted in transit and at rest
- Users can stop sharing instantly with the kill switch
- Persistent notification shown when tracking is active
- No covert tracking - all activity is transparent

## License

MIT License - See LICENSE file for details
