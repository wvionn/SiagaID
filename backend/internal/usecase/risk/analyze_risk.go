package risk

import (
	"context"
	"fmt"

	"github.com/siagaid/backend/internal/domain"
	"github.com/siagaid/backend/pkg/logger"
)

// GeminiClient defines the interface for Gemini AI client
type GeminiClient interface {
	AnalyzeEarthquakeRisk(ctx context.Context, earthquake *domain.Earthquake, populationDensity float64) (*domain.RiskAssessment, error)
}

// AnalyzeRiskUseCase handles analyzing earthquake risk using AI
type AnalyzeRiskUseCase struct {
	riskRepo       domain.RiskAssessmentRepository
	earthquakeRepo domain.EarthquakeRepository
	geminiClient   GeminiClient
	logger         logger.Logger
}

// NewAnalyzeRiskUseCase creates a new analyze risk use case
func NewAnalyzeRiskUseCase(
	riskRepo domain.RiskAssessmentRepository,
	earthquakeRepo domain.EarthquakeRepository,
	geminiClient GeminiClient,
) *AnalyzeRiskUseCase {
	return &AnalyzeRiskUseCase{
		riskRepo:       riskRepo,
		earthquakeRepo: earthquakeRepo,
		geminiClient:   geminiClient,
		logger:         logger.GetLogger("analyze_risk_usecase"),
	}
}

// Execute analyzes earthquake risk and stores the assessment
func (uc *AnalyzeRiskUseCase) Execute(ctx context.Context, earthquakeID string) (*domain.RiskAssessment, error) {
	// Get earthquake data
	earthquake, err := uc.earthquakeRepo.GetByID(ctx, earthquakeID)
	if err != nil {
		return nil, fmt.Errorf("failed to get earthquake: %w", err)
	}

	// Check if risk assessment already exists
	existing, err := uc.riskRepo.GetByEarthquakeID(ctx, earthquakeID)
	if err == nil && existing != nil {
		uc.logger.Info().Str("earthquake_id", earthquakeID).Msg("Risk assessment already exists")
		return existing, nil
	}

	// Only analyze if magnitude >= 5.0
	if earthquake.Magnitude < 5.0 {
		uc.logger.Info().
			Str("earthquake_id", earthquakeID).
			Float64("magnitude", earthquake.Magnitude).
			Msg("Magnitude below threshold, skipping risk analysis")
		return nil, fmt.Errorf("magnitude below threshold for risk analysis")
	}

	uc.logger.Info().Str("earthquake_id", earthquakeID).Msg("Analyzing earthquake risk with Gemini AI")

	// TODO: Get actual population density from a data source
	// For now, use a default value
	populationDensity := 1000.0

	// Analyze risk using Gemini AI
	assessment, err := uc.geminiClient.AnalyzeEarthquakeRisk(ctx, earthquake, populationDensity)
	if err != nil {
		uc.logger.Error().Err(err).Str("earthquake_id", earthquakeID).Msg("Failed to analyze risk with Gemini AI")
		return nil, fmt.Errorf("failed to analyze risk: %w", err)
	}

	// Store risk assessment
	if err := uc.riskRepo.Create(ctx, assessment); err != nil {
		uc.logger.Error().Err(err).Str("earthquake_id", earthquakeID).Msg("Failed to store risk assessment")
		return nil, fmt.Errorf("failed to store risk assessment: %w", err)
	}

	uc.logger.Info().
		Str("earthquake_id", earthquakeID).
		Str("risk_level", string(assessment.RiskLevel)).
		Msg("Successfully analyzed and stored risk assessment")

	return assessment, nil
}
