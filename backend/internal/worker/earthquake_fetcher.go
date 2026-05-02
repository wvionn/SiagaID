package worker

import (
	"context"
	"time"

	"github.com/siagaid/backend/internal/domain"
	"github.com/siagaid/backend/internal/usecase/earthquake"
	"github.com/siagaid/backend/internal/usecase/notification"
	"github.com/siagaid/backend/internal/usecase/risk"
	"github.com/siagaid/backend/pkg/logger"
)

// EarthquakeFetcher periodically fetches earthquake data from BMKG
type EarthquakeFetcher struct {
	fetchUseCase       *earthquake.FetchEarthquakeUseCase
	analyzeRiskUseCase *risk.AnalyzeRiskUseCase
	sendNotificationUC *notification.SendNotificationUseCase
	earthquakeRepo     domain.EarthquakeRepository
	interval           time.Duration
	logger             logger.Logger
}

// NewEarthquakeFetcher creates a new earthquake fetcher worker
func NewEarthquakeFetcher(
	fetchUseCase *earthquake.FetchEarthquakeUseCase,
	analyzeRiskUseCase *risk.AnalyzeRiskUseCase,
	sendNotificationUC *notification.SendNotificationUseCase,
	earthquakeRepo domain.EarthquakeRepository,
	interval time.Duration,
) *EarthquakeFetcher {
	return &EarthquakeFetcher{
		fetchUseCase:       fetchUseCase,
		analyzeRiskUseCase: analyzeRiskUseCase,
		sendNotificationUC: sendNotificationUC,
		earthquakeRepo:     earthquakeRepo,
		interval:           interval,
		logger:             logger.GetLogger("earthquake_fetcher"),
	}
}

// Start starts the earthquake fetcher worker
func (w *EarthquakeFetcher) Start(ctx context.Context) {
	w.logger.Info().Dur("interval", w.interval).Msg("Starting earthquake fetcher worker")

	ticker := time.NewTicker(w.interval)
	defer ticker.Stop()

	// Fetch immediately on start
	w.fetch(ctx)

	for {
		select {
		case <-ctx.Done():
			w.logger.Info().Msg("Stopping earthquake fetcher worker")
			return
		case <-ticker.C:
			w.fetch(ctx)
		}
	}
}

// fetch fetches earthquake data and processes it
func (w *EarthquakeFetcher) fetch(ctx context.Context) {
	w.logger.Info().Msg("Fetching earthquake data")

	// Get earthquakes before fetch to compare
	beforeFilter := domain.EarthquakeFilter{
		Limit: 1,
	}
	beforeEarthquakes, _ := w.earthquakeRepo.List(ctx, beforeFilter)

	// Fetch new earthquake data
	if err := w.fetchUseCase.Execute(ctx); err != nil {
		w.logger.Error().Err(err).Msg("Failed to fetch earthquake data")
		return
	}

	// Get earthquakes after fetch
	afterFilter := domain.EarthquakeFilter{
		Limit: 1,
	}
	afterEarthquakes, err := w.earthquakeRepo.List(ctx, afterFilter)
	if err != nil {
		w.logger.Error().Err(err).Msg("Failed to get earthquakes after fetch")
		return
	}

	// Check if there's a new earthquake
	if len(afterEarthquakes) == 0 {
		return
	}

	latestEarthquake := afterEarthquakes[0]

	// Check if this is actually a new earthquake
	isNew := len(beforeEarthquakes) == 0 || beforeEarthquakes[0].ID != latestEarthquake.ID

	if !isNew {
		return
	}

	w.logger.Info().
		Str("earthquake_id", latestEarthquake.ID).
		Float64("magnitude", latestEarthquake.Magnitude).
		Msg("New earthquake detected")

	// Analyze risk if magnitude >= 5.0
	if latestEarthquake.Magnitude >= 5.0 {
		w.logger.Info().Str("earthquake_id", latestEarthquake.ID).Msg("Analyzing earthquake risk")

		assessment, err := w.analyzeRiskUseCase.Execute(ctx, latestEarthquake.ID)
		if err != nil {
			w.logger.Error().Err(err).Str("earthquake_id", latestEarthquake.ID).Msg("Failed to analyze risk")
		} else {
			w.logger.Info().
				Str("earthquake_id", latestEarthquake.ID).
				Str("risk_level", string(assessment.RiskLevel)).
				Msg("Risk analysis completed")

			// Send notification
			if err := w.sendNotificationUC.SendEarthquakeNotification(ctx, latestEarthquake, assessment.RiskLevel); err != nil {
				w.logger.Error().Err(err).Str("earthquake_id", latestEarthquake.ID).Msg("Failed to send notification")
			}
		}
	}
}
