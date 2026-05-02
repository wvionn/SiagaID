package main

import (
	"context"
	"fmt"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/siagaid/backend/internal/delivery/http"
	"github.com/siagaid/backend/internal/infrastructure/config"
	"github.com/siagaid/backend/internal/repository/postgres"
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
	log := logger.GetLogger("main")

	log.Info().Msg("Starting SiagaID API server")

	// Connect to database
	db, err := postgres.NewDB(cfg.GetDatabaseDSN())
	if err != nil {
		log.Fatal().Err(err).Msg("Failed to connect to database")
	}
	defer db.Close()

	log.Info().Msg("Connected to database")

	// Run migrations
	log.Info().Msg("Running database migrations")
	if err := postgres.RunMigrations(db.DB, "migrations"); err != nil {
		log.Fatal().Err(err).Msg("Failed to run migrations")
	}

	log.Info().Msg("Database migrations completed")

	// Setup router
	e := http.SetupRouter(db, cfg)

	// Start server
	go func() {
		addr := fmt.Sprintf("%s:%s", cfg.API.Host, cfg.API.Port)
		log.Info().Str("address", addr).Msg("Starting HTTP server")

		if err := e.Start(addr); err != nil {
			log.Fatal().Err(err).Msg("Failed to start server")
		}
	}()

	// Wait for interrupt signal
	quit := make(chan os.Signal, 1)
	signal.Notify(quit, os.Interrupt, syscall.SIGTERM)
	<-quit

	log.Info().Msg("Shutting down server...")

	// Graceful shutdown
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	if err := e.Shutdown(ctx); err != nil {
		log.Fatal().Err(err).Msg("Server forced to shutdown")
	}

	log.Info().Msg("Server exited")
}
