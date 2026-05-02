package postgres

import (
	"context"
	"database/sql"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jmoiron/sqlx"
	"github.com/lib/pq"
	"github.com/siagaid/backend/internal/domain"
)

// EarthquakeRepository implements domain.EarthquakeRepository
type EarthquakeRepository struct {
	db *sqlx.DB
}

// NewEarthquakeRepository creates a new earthquake repository
func NewEarthquakeRepository(db *sqlx.DB) *EarthquakeRepository {
	return &EarthquakeRepository{db: db}
}

// Create creates a new earthquake record
func (r *EarthquakeRepository) Create(ctx context.Context, earthquake *domain.Earthquake) error {
	earthquake.ID = uuid.New().String()
	earthquake.CreatedAt = time.Now()

	query := `
		INSERT INTO earthquakes (id, magnitude, latitude, longitude, depth, location, timestamp, created_at)
		VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
	`

	_, err := r.db.ExecContext(ctx, query,
		earthquake.ID,
		earthquake.Magnitude,
		earthquake.Latitude,
		earthquake.Longitude,
		earthquake.Depth,
		earthquake.Location,
		earthquake.Timestamp,
		earthquake.CreatedAt,
	)

	if err != nil {
		if pqErr, ok := err.(*pq.Error); ok && pqErr.Code == "23505" {
			return domain.ErrDuplicate
		}
		return fmt.Errorf("failed to create earthquake: %w", err)
	}

	return nil
}

// GetByID retrieves an earthquake by ID
func (r *EarthquakeRepository) GetByID(ctx context.Context, id string) (*domain.Earthquake, error) {
	var earthquake domain.Earthquake

	query := `
		SELECT id, magnitude, latitude, longitude, depth, location, timestamp, created_at
		FROM earthquakes
		WHERE id = $1
	`

	err := r.db.GetContext(ctx, &earthquake, query, id)
	if err != nil {
		if err == sql.ErrNoRows {
			return nil, domain.ErrNotFound
		}
		return nil, fmt.Errorf("failed to get earthquake: %w", err)
	}

	return &earthquake, nil
}

// List retrieves earthquakes with filtering
func (r *EarthquakeRepository) List(ctx context.Context, filter domain.EarthquakeFilter) ([]*domain.Earthquake, error) {
	query := `
		SELECT id, magnitude, latitude, longitude, depth, location, timestamp, created_at
		FROM earthquakes
		WHERE 1=1
	`
	args := []interface{}{}
	argPos := 1

	if filter.MinMagnitude != nil {
		query += fmt.Sprintf(" AND magnitude >= $%d", argPos)
		args = append(args, *filter.MinMagnitude)
		argPos++
	}

	if filter.MaxMagnitude != nil {
		query += fmt.Sprintf(" AND magnitude <= $%d", argPos)
		args = append(args, *filter.MaxMagnitude)
		argPos++
	}

	if filter.StartTime != nil {
		query += fmt.Sprintf(" AND timestamp >= $%d", argPos)
		args = append(args, *filter.StartTime)
		argPos++
	}

	if filter.EndTime != nil {
		query += fmt.Sprintf(" AND timestamp <= $%d", argPos)
		args = append(args, *filter.EndTime)
		argPos++
	}

	query += " ORDER BY timestamp DESC"

	if filter.Limit > 0 {
		query += fmt.Sprintf(" LIMIT $%d", argPos)
		args = append(args, filter.Limit)
		argPos++
	}

	if filter.Offset > 0 {
		query += fmt.Sprintf(" OFFSET $%d", argPos)
		args = append(args, filter.Offset)
		argPos++
	}

	var earthquakes []*domain.Earthquake
	err := r.db.SelectContext(ctx, &earthquakes, query, args...)
	if err != nil {
		return nil, fmt.Errorf("failed to list earthquakes: %w", err)
	}

	return earthquakes, nil
}

// Exists checks if an earthquake with the same timestamp, magnitude, and location exists
func (r *EarthquakeRepository) Exists(ctx context.Context, timestamp time.Time, magnitude float64, location string) (bool, error) {
	var count int

	query := `
		SELECT COUNT(*)
		FROM earthquakes
		WHERE timestamp = $1 AND magnitude = $2 AND location = $3
	`

	err := r.db.GetContext(ctx, &count, query, timestamp, magnitude, location)
	if err != nil {
		return false, fmt.Errorf("failed to check earthquake existence: %w", err)
	}

	return count > 0, nil
}
