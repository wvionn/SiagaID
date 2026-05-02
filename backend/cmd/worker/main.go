package main

import (
	"context"
	"fmt"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/siagaid/backend/internal/infrastructure/bmkg"
	"github.com/siagaid/backend/internal/infrastructure/config"
	"github.com/siagaid/backend/internal/infrastructure/fcm"
	"github.com/siagaid/backend/internal/infrastructure/gemini"
	"github.com/siagaid/backend/internal/repository/postgres"
	"github.com/siagaid/backend/internal/usecase/earthquake"
	"github.com/siagaid/backend/internal/usecase/notification"
	"github.com/siagaid/backend/internal/usecase/risk"
	"github.com/siagaid/backend/internal/worker"
	"github.com/siagaid/backend/pkg/logger"
)

func main() {
	// Load configuration
	cfg, err := config.Load()
	if err != nil {
		fmt.Printf("Failed to load configuration: %v\n", err)
		os.Exit(1)
	}

	// Initialize logger
	logger.Init(cfg.Logging.Level)
	log := logger.GetLogger("worker")

	log.Info().Msg("Starting SiagaID background worker")

	// Connect to database
	db, err := postgres.NewDB(cfg.GetDatabaseDSN())
	if err != nil {
		log.Fatal().Err(err).Msg("Failed to connect to database")
	}
	defer db.Close()

	log.Info().Msg("Connected to database")

	// Initialize repositories
	earthquakeRepo := postgres.NewEarthquakeRepository(db)
	riskRepo := postgres.NewRiskAssessmentRepository(db)
	deviceRepo := postgres.NewUserDeviceRepository(db)

	// Initialize external clients
	bmkgClient := bmkg.NewClient(cfg.BMKG.APIURL)
	geminiClient := gemini.NewClient(cfg.Gemini.APIKey, cfg.Gemini.Model)

	ctx := context.Background()
	fcmClient, err := fcm.NewClient(ctx, cfg.FCM.CredentialsPath)
	if err != nil {
		log.Fatal().Err(err).Msg("Failed to initialize FCM client")
	}

	log.Info().Msg("Initialized external clients")

	// Initialize use cases
	fetchEarthquakeUC := earthquake.NewFetchEarthquakeUseCase(earthquakeRepo, bmkgClient)
	analyzeRiskUC := risk.NewAnalyzeRiskUseCase(riskRepo, earthquakeRepo, geminiClient)
	sendNotificationUC := notification.NewSendNotificationUseCase(deviceRepo, fcmClient)

	// Initialize worker
	fetchInterval := time.Duration(cfg.BMKG.FetchInterval) * time.Second
	earthquakeFetcher := worker.NewEarthquakeFetcher(
		fetchEarthquakeUC,
		analyzeRiskUC,
		sendNotificationUC,
		earthquakeRepo,
		fetchInterval,
	)

	// Start worker
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()

	go earthquakeFetcher.Start(ctx)

	// Wait for interrupt signal
	quit := make(chan os.Signal, 1)
	signal.Notify(quit, os.Interrupt, syscall.SIGTERM)
	<-quit

	log.Info().Msg("Shutting down worker...")
	cancel()

	// Give worker time to finish current task
	time.Sleep(2 * time.Second)

	log.Info().Msg("Worker exited")
}
