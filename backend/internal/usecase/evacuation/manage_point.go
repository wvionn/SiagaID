package evacuation

import (
	"context"
	"fmt"

	"github.com/siagaid/backend/internal/domain"
	"github.com/siagaid/backend/pkg/validator"
)

// ManagePointUseCase handles CRUD operations for evacuation points
type ManagePointUseCase struct {
	evacuationRepo domain.EvacuationPointRepository
}

// NewManagePointUseCase creates a new manage point use case
func NewManagePointUseCase(evacuationRepo domain.EvacuationPointRepository) *ManagePointUseCase {
	return &ManagePointUseCase{
		evacuationRepo: evacuationRepo,
	}
}

// Create creates a new evacuation point
func (uc *ManagePointUseCase) Create(ctx context.Context, point *domain.EvacuationPoint) error {
	// Validate coordinates
	if err := validator.ValidateCoordinates(point.Latitude, point.Longitude); err != nil {
		return fmt.Errorf("invalid coordinates: %w", err)
	}

	// Validate required fields
	if point.Name == "" {
		return fmt.Errorf("name is required")
	}
	if point.Address == "" {
		return fmt.Errorf("address is required")
	}
	if point.Capacity <= 0 {
		return fmt.Errorf("capacity must be greater than 0")
	}

	if err := uc.evacuationRepo.Create(ctx, point); err != nil {
		return fmt.Errorf("failed to create evacuation point: %w", err)
	}

	return nil
}

// Update updates an existing evacuation point
func (uc *ManagePointUseCase) Update(ctx context.Context, point *domain.EvacuationPoint) error {
	// Validate coordinates
	if err := validator.ValidateCoordinates(point.Latitude, point.Longitude); err != nil {
		return fmt.Errorf("invalid coordinates: %w", err)
	}

	// Validate required fields
	if point.Name == "" {
		return fmt.Errorf("name is required")
	}
	if point.Address == "" {
		return fmt.Errorf("address is required")
	}
	if point.Capacity <= 0 {
		return fmt.Errorf("capacity must be greater than 0")
	}

	if err := uc.evacuationRepo.Update(ctx, point); err != nil {
		return fmt.Errorf("failed to update evacuation point: %w", err)
	}

	return nil
}

// Delete deletes an evacuation point
func (uc *ManagePointUseCase) Delete(ctx context.Context, id string) error {
	if err := uc.evacuationRepo.Delete(ctx, id); err != nil {
		return fmt.Errorf("failed to delete evacuation point: %w", err)
	}

	return nil
}

// GetByID retrieves an evacuation point by ID
func (uc *ManagePointUseCase) GetByID(ctx context.Context, id string) (*domain.EvacuationPoint, error) {
	point, err := uc.evacuationRepo.GetByID(ctx, id)
	if err != nil {
		return nil, fmt.Errorf("failed to get evacuation point: %w", err)
	}

	return point, nil
}
