package risk

import (
	"context"
	"fmt"

	"github.com/siagaid/backend/internal/domain"
)

// GetRiskUseCase handles retrieving risk assessment for an earthquake
type GetRiskUseCase struct {
	riskRepo domain.RiskAssessmentRepository
}

// NewGetRiskUseCase creates a new get risk use case
func NewGetRiskUseCase(riskRepo domain.RiskAssessmentRepository) *GetRiskUseCase {
	return &GetRiskUseCase{
		riskRepo: riskRepo,
	}
}

// Execute retrieves risk assessment by earthquake ID
func (uc *GetRiskUseCase) Execute(ctx context.Context, earthquakeID string) (*domain.RiskAssessment, error) {
	assessment, err := uc.riskRepo.GetByEarthquakeID(ctx, earthquakeID)
	if err != nil {
		return nil, fmt.Errorf("failed to get risk assessment: %w", err)
	}

	return assessment, nil
}
