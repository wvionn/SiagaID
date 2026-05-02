package domain

import (
	"context"
	"time"
)

// EvacuationPoint represents a safe evacuation location
type EvacuationPoint struct {
	ID           string    `json:"id" db:"id"`
	Name         string    `json:"name" db:"name"`
	Address      string    `json:"address" db:"address"`
	Latitude     float64   `json:"latitude" db:"latitude"`
	Longitude    float64   `json:"longitude" db:"longitude"`
	Capacity     int       `json:"capacity" db:"capacity"`
	FacilityType string    `json:"facility_type" db:"facility_type"`
	CreatedAt    time.Time `json:"created_at" db:"created_at"`
	UpdatedAt    time.Time `json:"updated_at" db:"updated_at"`
}

// EvacuationPointWithDistance extends EvacuationPoint with distance information
type EvacuationPointWithDistance struct {
	EvacuationPoint
	DistanceMeters float64 `json:"distance_meters" db:"distance_meters"`
}

// EvacuationPointRepository defines the interface for evacuation point data access
type EvacuationPointRepository interface {
	Create(ctx context.Context, point *EvacuationPoint) error
	Update(ctx context.Context, point *EvacuationPoint) error
	Delete(ctx context.Context, id string) error
	GetByID(ctx context.Context, id string) (*EvacuationPoint, error)
	FindNearest(ctx context.Context, lat, lon float64, radiusKm float64, limit int) ([]*EvacuationPointWithDistance, error)
}
