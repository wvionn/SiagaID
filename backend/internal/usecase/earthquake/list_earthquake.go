package earthquake

import (
	"context"
	"fmt"

	"github.com/siagaid/backend/internal/domain"
)

// ListEarthquakeUseCase handles listing earthquakes with filters
type ListEarthquakeUseCase struct {
	earthquakeRepo domain.EarthquakeRepository
}

// NewListEarthquakeUseCase creates a new list earthquake use case
func NewListEarthquakeUseCase(earthquakeRepo domain.EarthquakeRepository) *ListEarthquakeUseCase {
	return &ListEarthquakeUseCase{
		earthquakeRepo: earthquakeRepo,
	}
}

// Execute retrieves earthquakes with the specified filter
func (uc *ListEarthquakeUseCase) Execute(ctx context.Context, filter domain.EarthquakeFilter) ([]*domain.Earthquake, error) {
	// Set default limit if not specified
	if filter.Limit == 0 {
		filter.Limit = 50
	}

	earthquakes, err := uc.earthquakeRepo.List(ctx, filter)
	if err != nil {
		return nil, fmt.Errorf("failed to list earthquakes: %w", err)
	}

	return earthquakes, nil
}
