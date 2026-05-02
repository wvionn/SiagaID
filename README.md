# SiagaID - Earthquake Mitigation System

SiagaID adalah sistem mitigasi bencana gempa bumi real-time yang terdiri dari backend service (Golang) dan mobile application (Flutter). Sistem ini mengintegrasikan data dari BMKG, analisis risiko menggunakan Gemini AI, pencarian titik evakuasi dengan PostGIS, dan push notification melalui Firebase Cloud Messaging.

## 🌟 Fitur Utama

### Backend
- ✅ Fetching otomatis data gempa dari BMKG API setiap 60 detik
- ✅ Analisis risiko gempa menggunakan Gemini AI
- ✅ Pencarian titik evakuasi terdekat dengan PostGIS spatial query
- ✅ Push notification untuk gempa magnitude ≥ 5.0
- ✅ RESTful API dengan Echo framework
- ✅ Clean Architecture dengan separation of concerns
- ✅ Database migrations otomatis
- ✅ Rate limiting dan JWT authentication
- ✅ Comprehensive error handling dan logging

### Mobile
- ✅ Daftar gempa bumi terkini dengan filter
- ✅ Detail informasi gempa dan analisis risiko AI
- ✅ Peta interaktif dengan OpenStreetMap
- ✅ Pencarian titik evakuasi terdekat berdasarkan lokasi
- ✅ Push notification untuk gempa signifikan
- ✅ Mode offline dengan caching data lokal
- ✅ BLoC pattern untuk state management
- ✅ Clean Architecture

## 🏗️ Arsitektur Sistem

```
┌─────────────────┐
│  Mobile App     │
│  (Flutter)      │
└────────┬────────┘
         │ HTTP/REST
         ▼
┌─────────────────┐
│  API Server     │
│  (Golang/Echo)  │
└────────┬────────┘
         │
    ┌────┴────┬──────────┬──────────┐
    ▼         ▼          ▼          ▼
┌────────┐ ┌──────┐ ┌────────┐ ┌──────┐
│ BMKG   │ │Gemini│ │PostGIS │ │ FCM  │
│ API    │ │  AI  │ │   DB   │ │      │
└────────┘ └──────┘ └────────┘ └──────┘
```

## 📁 Struktur Project

```
siagaid/
├── backend/                 # Backend service (Golang)
│   ├── cmd/                # Entry points (API & Worker)
│   ├── internal/           # Private application code
│   │   ├── domain/        # Business entities
│   │   ├── usecase/       # Business logic
│   │   ├── repository/    # Data access
│   │   ├── delivery/      # HTTP handlers
│   │   ├── infrastructure/# External services
│   │   └── worker/        # Background workers
│   ├── pkg/               # Public libraries
│   ├── migrations/        # Database migrations
│   └── docker/            # Docker files
│
├── mobile/                 # Mobile application (Flutter)
│   ├── lib/
│   │   ├── core/         # Core functionality
│   │   ├── features/     # Feature modules
│   │   └── shared/       # Shared components
│   └── test/             # Tests
│
└── .github/               # CI/CD workflows
```

## 🚀 Quick Start

### Prerequisites

**Backend:**
- Go 1.21+
- PostgreSQL 15+ dengan PostGIS 3.3+
- Docker & Docker Compose
- Gemini API Key
- Firebase Cloud Messaging credentials

**Mobile:**
- Flutter 3.16+
- Dart 3.0+
- Android Studio / Xcode
- Firebase account

### Setup Backend

```bash
cd backend

# Copy environment file
cp .env.example .env

# Edit .env dengan konfigurasi Anda
# DATABASE_PASSWORD, GEMINI_API_KEY, FCM_CREDENTIALS_PATH, JWT_SECRET

# Start dengan Docker Compose
docker-compose up -d

# Atau run manual
make migrate-up
make run-api      # Terminal 1
make run-worker   # Terminal 2
```

API akan berjalan di `http://localhost:8080`

### Setup Mobile

```bash
cd mobile

# Install dependencies
flutter pub get

# Copy environment file
cp .env.example .env

# Edit .env dengan konfigurasi Anda
# API_BASE_URL, FIREBASE_*

# Setup Firebase
# Download google-services.json dan GoogleService-Info.plist
# Letakkan di android/app/ dan ios/Runner/

# Generate code
flutter pub run build_runner build --delete-conflicting-outputs

# Run app
flutter run
```

## 📚 API Documentation

### Public Endpoints

```
GET  /health                              # Health check
GET  /api/v1/earthquakes                  # List earthquakes
GET  /api/v1/earthquakes/:id              # Get earthquake detail
GET  /api/v1/earthquakes/:id/risk         # Get risk assessment
GET  /api/v1/evacuation-points/nearest    # Find nearest evacuation points
POST /api/v1/devices/register             # Register device for notifications
DELETE /api/v1/devices/unregister         # Unregister device
```

### Admin Endpoints (require JWT)

```
POST   /api/v1/evacuation-points          # Create evacuation point
PUT    /api/v1/evacuation-points/:id      # Update evacuation point
DELETE /api/v1/evacuation-points/:id      # Delete evacuation point
```

### Example Request

```bash
# Get earthquakes with filters
curl "http://localhost:8080/api/v1/earthquakes?min_magnitude=5.0&limit=10"

# Find nearest evacuation points
curl "http://localhost:8080/api/v1/evacuation-points/nearest?latitude=-7.2575&longitude=112.7521"

# Register device for notifications
curl -X POST http://localhost:8080/api/v1/devices/register \
  -H "Content-Type: application/json" \
  -d '{"fcm_token":"your-fcm-token"}'
```

## 🧪 Testing

### Backend

```bash
cd backend

# Run all tests
make test

# Run integration tests
make test-integration

# Run with coverage
go test -v -cover ./...
```

### Mobile

```bash
cd mobile

# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run integration tests
flutter test integration_test/
```

## 🐳 Docker Deployment

```bash
cd backend

# Build images
make docker-build

# Start all services
make docker-up

# View logs
make docker-logs

# Stop services
make docker-down
```

Services yang akan berjalan:
- PostgreSQL dengan PostGIS: `localhost:5432`
- API Server: `localhost:8080`
- Background Worker

## 🔧 Configuration

### Backend Environment Variables

```env
# Database
DATABASE_HOST=localhost
DATABASE_PORT=5432
DATABASE_NAME=siagaid
DATABASE_USER=postgres
DATABASE_PASSWORD=secret

# BMKG API
BMKG_API_URL=https://data.bmkg.go.id/DataMKG/TEWS/
BMKG_FETCH_INTERVAL=60

# Gemini AI
GEMINI_API_KEY=your-gemini-api-key
GEMINI_MODEL=gemini-pro

# Firebase Cloud Messaging
FCM_CREDENTIALS_PATH=/path/to/firebase-credentials.json

# API Server
API_PORT=8080
JWT_SECRET=your-jwt-secret

# Logging
LOG_LEVEL=info

# Rate Limiting
RATE_LIMIT_REQUESTS_PER_MINUTE=100
```

### Mobile Environment Variables

```env
# API
API_BASE_URL=https://api.siagaid.com
API_TIMEOUT_SECONDS=30

# Firebase
FIREBASE_API_KEY=your-firebase-api-key
FIREBASE_APP_ID=your-firebase-app-id
FIREBASE_MESSAGING_SENDER_ID=your-sender-id
FIREBASE_PROJECT_ID=your-project-id

# OpenStreetMap
OSM_TILE_URL=https://tile.openstreetmap.org/{z}/{x}/{y}.png

# Feature Flags
ENABLE_OFFLINE_MODE=true
ENABLE_PUSH_NOTIFICATIONS=true
```

## 📖 Documentation

- [Backend README](backend/README.md)
- [Mobile README](mobile/README.md)
- [Requirements Document](.kiro/specs/siaga-id-earthquake-mitigation-system/requirements.md)
- [Design Document](.kiro/specs/siaga-id-earthquake-mitigation-system/design.md)

## 🛠️ Technology Stack

### Backend
- **Language**: Golang 1.21+
- **Web Framework**: Echo v4
- **Database**: PostgreSQL 15+ with PostGIS 3.3+
- **AI**: Google Gemini AI
- **Push Notifications**: Firebase Cloud Messaging
- **Migration**: golang-migrate
- **Testing**: testify, go-sqlmock

### Frontend
- **Framework**: Flutter 3.16+
- **State Management**: flutter_bloc
- **Maps**: flutter_map with OpenStreetMap
- **HTTP Client**: dio
- **Local Storage**: sqflite, shared_preferences
- **Push Notifications**: firebase_messaging

### Infrastructure
- **Containerization**: Docker, docker-compose
- **CI/CD**: GitHub Actions

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License.

## 👥 Authors

SiagaID Development Team

## 🙏 Acknowledgments

- BMKG untuk data gempa bumi
- Google Gemini AI untuk analisis risiko
- OpenStreetMap untuk peta
- Firebase untuk push notifications
