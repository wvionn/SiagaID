# SiagaID Backend

Backend service untuk sistem mitigasi bencana gempa bumi SiagaID.

## Fitur

- Fetching otomatis data gempa dari BMKG API
- Analisis risiko menggunakan Gemini AI
- Pencarian titik evakuasi terdekat dengan PostGIS
- Push notification melalui Firebase Cloud Messaging
- RESTful API dengan Echo framework
- Clean Architecture
- Database migrations
- Rate limiting
- JWT authentication

## Prerequisites

- Go 1.21+
- PostgreSQL 15+ dengan PostGIS 3.3+
- Docker & Docker Compose (optional)
- Gemini API Key
- Firebase Cloud Messaging credentials

## Setup

### 1. Clone repository

```bash
git clone <repository-url>
cd backend
```

### 2. Install dependencies

```bash
go mod download
```

### 3. Setup environment variables

```bash
cp .env.example .env
```

Edit `.env` dan isi dengan konfigurasi yang sesuai:

```env
DATABASE_PASSWORD=your-password
GEMINI_API_KEY=your-gemini-api-key
FCM_CREDENTIALS_PATH=/path/to/firebase-credentials.json
JWT_SECRET=your-jwt-secret
```

### 4. Setup database

Menggunakan Docker:

```bash
docker-compose up -d postgres
```

Atau install PostgreSQL dengan PostGIS secara manual.

### 5. Run migrations

```bash
make migrate-up
```

### 6. Run application

Run API server:

```bash
make run-api
```

Run background worker (di terminal terpisah):

```bash
make run-worker
```

## Docker Deployment

Build dan run semua services:

```bash
make docker-build
make docker-up
```

View logs:

```bash
make docker-logs
```

Stop services:

```bash
make docker-down
```

## API Endpoints

### Public Endpoints

- `GET /health` - Health check
- `GET /api/v1/earthquakes` - List earthquakes
- `GET /api/v1/earthquakes/:id` - Get earthquake by ID
- `GET /api/v1/earthquakes/:id/risk` - Get risk assessment
- `GET /api/v1/evacuation-points/nearest` - Find nearest evacuation points
- `POST /api/v1/devices/register` - Register device for notifications
- `DELETE /api/v1/devices/unregister` - Unregister device

### Admin Endpoints (require JWT)

- `POST /api/v1/evacuation-points` - Create evacuation point
- `PUT /api/v1/evacuation-points/:id` - Update evacuation point
- `DELETE /api/v1/evacuation-points/:id` - Delete evacuation point

## Testing

Run tests:

```bash
make test
```

Run integration tests:

```bash
make test-integration
```

## Project Structure

```
backend/
├── cmd/                    # Entry points
│   ├── api/               # API server
│   └── worker/            # Background worker
├── internal/              # Private application code
│   ├── domain/           # Business entities and interfaces
│   ├── usecase/          # Business logic
│   ├── repository/       # Data access implementations
│   ├── delivery/         # HTTP handlers and middleware
│   ├── infrastructure/   # External service clients
│   └── worker/           # Background workers
├── pkg/                   # Public libraries
├── migrations/            # Database migrations
├── docker/               # Docker files
└── tests/                # Tests
```

## License

MIT
