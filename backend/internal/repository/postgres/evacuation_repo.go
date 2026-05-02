package postgres

import (
	"context"
	"database/sql"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jmoiron/sqlx"
	"github.com/siagaid/backend/internal/domain"
)

// EvacuationPointRepository implements domain.EvacuationPointRepository
type EvacuationPointRepository struct {
	db *sqlx.DB
}

// NewEvacuationPointRepository creates a new evacuation point repository
func NewEvacuationPointRepository(db *sqlx.DB) *EvacuationPointRepository {
	return &EvacuationPointRepository{db: db}
}

// Create creates a new evacuation point record
func (r *EvacuationPointRepository) Create(ctx context.Context, point *domain.EvacuationPoint) error {
	point.ID = uuid.New().String()
	point.CreatedAt = time.Now()
	point.UpdatedAt = time.Now()

	query := `
		INSERT INTO evacuation_points (id, name, address, latitude, longitude, location, capacity, facility_type, created_at, updated_at)
		VALUES ($1, $2, $3, $4, $5, ST_SetSRID(ST_MakePoint($6, $7), 4326)::geography, $8, $9, $10, $11)
	`

	_, err := r.db.ExecContext(ctx, query,
		point.ID,
		point.Name,
		point.Address,
		point.Latitude,
		point.Longitude,
		point.Longitude,
		point.Latitude,
		point.Capacity,
		point.FacilityType,
		point.CreatedAt,
		point.UpdatedAt,
	)

	if err != nil {
		return fmt.Errorf("failed to create evacuation point: %w", err)
	}

	return nil
}

// Update updates an existing evacuation point
func (r *EvacuationPointRepository) Update(ctx context.Context, point *domain.EvacuationPoint) error {
	point.UpdatedAt = time.Now()

	query := `
		UPDATE evacuation_points
		SET name = $1, address = $2, latitude = $3, longitude = $4, 
		    location = ST_SetSRID(ST_MakePoint($5, $6), 4326)::geography,
		    capacity = $7, facility_type = $8, updated_at = $9
		WHERE id = $10
	`

	result, err := r.db.ExecContext(ctx, query,
		point.Name,
		point.Address,
		point.Latitude,
		point.Longitude,
		point.Longitude,
		point.Latitude,
		point.Capacity,
		point.FacilityType,
		point.UpdatedAt,
		point.ID,
	)

	if err != nil {
		return fmt.Errorf("failed to update evacuation point: %w", err)
	}

	rowsAffected, err := result.RowsAffected()
	if err != nil {
		return fmt.Errorf("failed to get rows affected: %w", err)
	}

	if rowsAffected == 0 {
		return domain.ErrNotFound
	}

	return nil
}

// Delete deletes an evacuation point by ID
func (r *EvacuationPointRepository) Delete(ctx context.Context, id string) error {
	query := `DELETE FROM evacuation_points WHERE id = $1`

	result, err := r.db.ExecContext(ctx, query, id)
	if err != nil {
		return fmt.Errorf("failed to delete evacuation point: %w", err)
	}

	rowsAffected, err := result.RowsAffected()
	if err != nil {
		return fmt.Errorf("failed to get rows affected: %w", err)
	}

	if rowsAffected == 0 {
		return domain.ErrNotFound
	}

	return nil
}

// GetByID retrieves an evacuation point by ID
func (r *EvacuationPointRepository) GetByID(ctx context.Context, id string) (*domain.EvacuationPoint, error) {
	var point domain.EvacuationPoint

	query := `
		SELECT id, name, address, latitude, longitude, capacity, facility_type, created_at, updated_at
		FROM evacuation_points
		WHERE id = $1
	`

	err := r.db.GetContext(ctx, &point, query, id)
	if err != nil {
		if err == sql.ErrNoRows {
			return nil, domain.ErrNotFound
		}
		return nil, fmt.Errorf("failed to get evacuation point: %w", err)
	}

	return &point, nil
}

// FindNearest finds the nearest evacuation points to a given location
func (r *EvacuationPointRepository) FindNearest(ctx context.Context, lat, lon float64, radiusKm float64, limit int) ([]*domain.EvacuationPointWithDistance, error) {
	query := `
		SELECT 
			id, name, address, latitude, longitude, capacity, facility_type, created_at, updated_at,
			ST_Distance(location, ST_SetSRID(ST_MakePoint($1, $2), 4326)::geography) as distance_meters
		FROM evacuation_points
		WHERE ST_DWithin(location, ST_SetSRID(ST_MakePoint($1, $2), 4326)::geography, $3)
		ORDER BY distance_meters ASC
		LIMIT $4
	`

	radiusMeters := radiusKm * 1000

	var points []*domain.EvacuationPointWithDistance
	err := r.db.SelectContext(ctx, &points, query, lon, lat, radiusMeters, limit)
	if err != nil {
		return nil, fmt.Errorf("failed to find nearest evacuation points: %w", err)
	}

	// If no points found within initial radius, try extended radius
	if len(points) == 0 && radiusKm == 10 {
		return r.FindNearest(ctx, lat, lon, 25, limit)
	}

	return points, nil
}
