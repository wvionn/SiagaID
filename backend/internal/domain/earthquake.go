package domain

import (
	"context"
	"time"
)

// Earthquake represents an earthquake event entity
type Earthquake struct {
	ID        string    `json:"id" db:"id"`
	Magnitude float64   `json:"magnitude" db:"magnitude"`
	Latitude  float64   `json:"latitude" db:"latitude"`
	Longitude float64   `json:"longitude" db:"longitude"`
	Depth     float64   `json:"depth" db:"depth"`
	Location  string    `json:"location" db:"location"`
	Timestamp time.Time `json:"timestamp" db:"timestamp"`
	CreatedAt time.Time `json:"created_at" db:"created_at"`
}

// EarthquakeFilter represents filtering options for earthquake queries
type EarthquakeFilter struct {
	MinMagnitude *float64   `json:"min_magnitude,omitempty"`
	MaxMagnitude *float64   `json:"max_magnitude,omitempty"`
	StartTime    *time.Time `json:"start_time,omitempty"`
	EndTime      *time.Time `json:"end_time,omitempty"`
	Limit        int        `json:"limit"`
	Offset       int        `json:"offset"`
}

// EarthquakeRepository defines the interface for earthquake data access
type EarthquakeRepository interface {
	Create(ctx context.Context, earthquake *Earthquake) error
	GetByID(ctx context.Context, id string) (*Earthquake, error)
	List(ctx context.Context, filter EarthquakeFilter) ([]*Earthquake, error)
	Exists(ctx context.Context, timestamp time.Time, magnitude float64, location string) (bool, error)
}
