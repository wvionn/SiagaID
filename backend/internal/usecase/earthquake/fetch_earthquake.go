package earthquake

import (
	"context"
	"fmt"

	"github.com/siagaid/backend/internal/domain"
	"github.com/siagaid/backend/pkg/logger"
)

// BMKGClient defines the interface for BMKG API client
type BMKGClient interface {
	FetchLatestEarthquakes(ctx context.Context) ([]*domain.Earthquake, error)
}

// FetchEarthquakeUseCase handles fetching earthquake data from BMKG
type FetchEarthquakeUseCase struct {
	earthquakeRepo domain.EarthquakeRepository
	bmkgClient     BMKGClient
	logger         logger.Logger
}

// NewFetchEarthquakeUseCase creates a new fetch earthquake use case
func NewFetchEarthquakeUseCase(
	earthquakeRepo domain.EarthquakeRepository,
	bmkgClient BMKGClient,
) *FetchEarthquakeUseCase {
	return &FetchEarthquakeUseCase{
		earthquakeRepo: earthquakeRepo,
		bmkgClient:     bmkgClient,
		logger:         logger.GetLogger("fetch_earthquake_usecase"),
	}
}

// Execute fetches earthquake data from BMKG and stores it
func (uc *FetchEarthquakeUseCase) Execute(ctx context.Context) error {
	uc.logger.Info().Msg("Fetching earthquake data from BMKG")

	earthquakes, err := uc.bmkgClient.FetchLatestEarthquakes(ctx)
	if err != nil {
		uc.logger.Error().Err(err).Msg("Failed to fetch earthquake data from BMKG")
		return fmt.Errorf("failed to fetch from BMKG: %w", err)
	}

	uc.logger.Info().Int("count", len(earthquakes)).Msg("Fetched earthquakes from BMKG")

	for _, earthquake := range earthquakes {
		// Check if earthquake already exists
		exists, err := uc.earthquakeRepo.Exists(ctx, earthquake.Timestamp, earthquake.Magnitude, earthquake.Location)
		if err != nil {
			uc.logger.Error().Err(err).Msg("Failed to check earthquake existence")
			continue
		}

		if exists {
			uc.logger.Info().
				Str("location", earthquake.Location).
				Float64("magnitude", earthquake.Magnitude).
				Msg("Duplicate earthquake detected, skipping")
			continue
		}

		// Validate earthquake data
		if earthquake.Magnitude <= 0 {
			uc.logger.Warn().Float64("magnitude", earthquake.Magnitude).Msg("Invalid magnitude, skipping")
			continue
		}

		if earthquake.Depth < 0 {
			uc.logger.Warn().Float64("depth", earthquake.Depth).Msg("Invalid depth, skipping")
			continue
		}

		if earthquake.Latitude < -90 || earthquake.Latitude > 90 {
			uc.logger.Warn().Float64("latitude", earthquake.Latitude).Msg("Invalid latitude, skipping")
			continue
		}

		if earthquake.Longitude < -180 || earthquake.Longitude > 180 {
			uc.logger.Warn().Float64("longitude", earthquake.Longitude).Msg("Invalid longitude, skipping")
			continue
		}

		// Store earthquake
		if err := uc.earthquakeRepo.Create(ctx, earthquake); err != nil {
			uc.logger.Error().Err(err).
				Str("location", earthquake.Location).
				Float64("magnitude", earthquake.Magnitude).
				Msg("Failed to store earthquake")
			continue
		}

		uc.logger.Info().
			Str("id", earthquake.ID).
			Str("location", earthquake.Location).
			Float64("magnitude", earthquake.Magnitude).
			Msg("Successfully stored earthquake")
	}

	return nil
}
