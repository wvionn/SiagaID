# SiagaID Mobile

Aplikasi mobile untuk sistem mitigasi bencana gempa bumi SiagaID.

## Fitur

- Daftar gempa bumi terkini
- Detail informasi gempa dan analisis risiko
- Peta interaktif dengan OpenStreetMap
- Pencarian titik evakuasi terdekat
- Push notification untuk gempa signifikan
- Mode offline dengan caching data
- Lokasi pengguna real-time

## Prerequisites

- Flutter 3.16+
- Dart 3.0+
- Android Studio / Xcode
- Firebase account (untuk push notifications)

## Setup

### 1. Clone repository

```bash
git clone <repository-url>
cd mobile
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Setup environment variables

```bash
cp .env.example .env
```

Edit `.env` dan isi dengan konfigurasi yang sesuai:

```env
API_BASE_URL=https://api.siagaid.com
FIREBASE_API_KEY=your-firebase-api-key
FIREBASE_APP_ID=your-firebase-app-id
FIREBASE_MESSAGING_SENDER_ID=your-sender-id
FIREBASE_PROJECT_ID=your-project-id
```

### 4. Setup Firebase

1. Buat project di [Firebase Console](https://console.firebase.google.com/)
2. Download `google-services.json` (Android) dan `GoogleService-Info.plist` (iOS)
3. Letakkan file tersebut di:
   - Android: `android/app/google-services.json`
   - iOS: `ios/Runner/GoogleService-Info.plist`

### 5. Generate code

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 6. Run application

```bash
flutter run
```

## Build

### Android

```bash
flutter build apk --release
```

atau untuk App Bundle:

```bash
flutter build appbundle --release
```

### iOS

```bash
flutter build ios --release
```

## Testing

Run tests:

```bash
flutter test
```

Run widget tests:

```bash
flutter test --coverage
```

## Project Structure

```
mobile/
├── lib/
│   ├── core/                  # Core functionality
│   │   ├── config/           # App configuration
│   │   ├── constants/        # Constants
│   │   ├── di/              # Dependency injection
│   │   ├── error/           # Error handling
│   │   ├── network/         # Network client
│   │   └── utils/           # Utilities
│   ├── features/             # Feature modules
│   │   ├── earthquake/      # Earthquake feature
│   │   ├── risk/            # Risk assessment feature
│   │   ├── evacuation/      # Evacuation points feature
│   │   ├── map/             # Map feature
│   │   └── notification/    # Notification feature
│   ├── shared/              # Shared components
│   │   ├── theme/          # App theme
│   │   └── widgets/        # Reusable widgets
│   ├── app.dart            # App widget
│   └── main.dart           # Entry point
├── test/                    # Tests
├── assets/                  # Assets (images, icons)
└── pubspec.yaml            # Dependencies
```

## Architecture

Aplikasi ini menggunakan **Clean Architecture** dengan **BLoC** pattern untuk state management:

- **Presentation Layer**: UI, Widgets, BLoC
- **Domain Layer**: Entities, Use Cases, Repository Interfaces
- **Data Layer**: Models, Data Sources, Repository Implementations

## Dependencies

### State Management
- `flutter_bloc` - BLoC pattern implementation
- `equatable` - Value equality

### Networking
- `dio` - HTTP client
- `retrofit` - Type-safe REST client

### Local Storage
- `sqflite` - SQLite database
- `shared_preferences` - Key-value storage
- `flutter_secure_storage` - Secure storage

### Maps
- `flutter_map` - OpenStreetMap integration
- `latlong2` - Latitude/longitude utilities

### Firebase
- `firebase_core` - Firebase core
- `firebase_messaging` - Push notifications

### Location
- `geolocator` - Location services
- `permission_handler` - Permission handling

### UI
- `intl` - Internationalization
- `cached_network_image` - Image caching
- `shimmer` - Loading shimmer effect

### Utilities
- `get_it` - Dependency injection
- `dartz` - Functional programming
- `logger` - Logging

## License

MIT
