package evacuation

import (
	"context"
	"fmt"

	"github.com/siagaid/backend/internal/domain"
	"github.com/siagaid/backend/pkg/validator"
)

// FindNearestUseCase handles finding nearest evacuation points
type FindNearestUseCase struct {
	evacuationRepo domain.EvacuationPointRepository
}

// NewFindNearestUseCase creates a new find nearest use case
func NewFindNearestUseCase(evacuationRepo domain.EvacuationPointRepository) *FindNearestUseCase {
	return &FindNearestUseCase{
		evacuationRepo: evacuationRepo,
	}
}

// Execute finds the nearest evacuation points to a given location
func (uc *FindNearestUseCase) Execute(ctx context.Context, lat, lon float64) ([]*domain.EvacuationPointWithDistance, error) {
	// Validate coordinates
	if err := validator.ValidateCoordinates(lat, lon); err != nil {
		return nil, fmt.Errorf("invalid coordinates: %w", err)
	}

	// Search within 10km radius, limit to 10 results
	points, err := uc.evacuationRepo.FindNearest(ctx, lat, lon, 10.0, 10)
	if err != nil {
		return nil, fmt.Errorf("failed to find nearest evacuation points: %w", err)
	}

	return points, nil
}
