package earthquake

import (
	"context"
	"fmt"

	"github.com/siagaid/backend/internal/domain"
)

// GetEarthquakeUseCase handles retrieving a single earthquake by ID
type GetEarthquakeUseCase struct {
	earthquakeRepo domain.EarthquakeRepository
}

// NewGetEarthquakeUseCase creates a new get earthquake use case
func NewGetEarthquakeUseCase(earthquakeRepo domain.EarthquakeRepository) *GetEarthquakeUseCase {
	return &GetEarthquakeUseCase{
		earthquakeRepo: earthquakeRepo,
	}
}

// Execute retrieves an earthquake by ID
func (uc *GetEarthquakeUseCase) Execute(ctx context.Context, id string) (*domain.Earthquake, error) {
	earthquake, err := uc.earthquakeRepo.GetByID(ctx, id)
	if err != nil {
		return nil, fmt.Errorf("failed to get earthquake: %w", err)
	}

	return earthquake, nil
}
