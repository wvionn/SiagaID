package http

import (
	"github.com/jmoiron/sqlx"
	"github.com/labstack/echo/v4"
	"github.com/siagaid/backend/internal/delivery/http/handler"
	"github.com/siagaid/backend/internal/delivery/http/middleware"
	"github.com/siagaid/backend/internal/infrastructure/config"
	"github.com/siagaid/backend/internal/repository/postgres"
	"github.com/siagaid/backend/internal/usecase/device"
	"github.com/siagaid/backend/internal/usecase/earthquake"
	"github.com/siagaid/backend/internal/usecase/evacuation"
	"github.com/siagaid/backend/internal/usecase/risk"
)

// SetupRouter sets up the HTTP router with all routes and middleware
func SetupRouter(db *sqlx.DB, cfg *config.Config) *echo.Echo {
	e := echo.New()

	// Middleware
	e.Use(middleware.LoggerMiddleware())
	e.Use(middleware.CORSMiddleware())

	// Rate limiting
	rateLimiter := middleware.NewRateLimiter(cfg.RateLimit.RequestsPerMinute)
	e.Use(rateLimiter.Middleware())

	// Repositories
	earthquakeRepo := postgres.NewEarthquakeRepository(db)
	riskRepo := postgres.NewRiskAssessmentRepository(db)
	evacuationRepo := postgres.NewEvacuationPointRepository(db)
	deviceRepo := postgres.NewUserDeviceRepository(db)

	// Use cases
	listEarthquakeUC := earthquake.NewListEarthquakeUseCase(earthquakeRepo)
	getEarthquakeUC := earthquake.NewGetEarthquakeUseCase(earthquakeRepo)
	getRiskUC := risk.NewGetRiskUseCase(riskRepo)
	findNearestUC := evacuation.NewFindNearestUseCase(evacuationRepo)
	managePointUC := evacuation.NewManagePointUseCase(evacuationRepo)
	registerDeviceUC := device.NewRegisterDeviceUseCase(deviceRepo)

	// Handlers
	healthHandler := handler.NewHealthHandler(db)
	earthquakeHandler := handler.NewEarthquakeHandler(listEarthquakeUC, getEarthquakeUC)
	riskHandler := handler.NewRiskHandler(getRiskUC)
	evacuationHandler := handler.NewEvacuationHandler(findNearestUC, managePointUC)
	deviceHandler := handler.NewDeviceHandler(registerDeviceUC)

	// Public routes
	e.GET("/health", healthHandler.Check)

	// API v1 routes
	v1 := e.Group("/api/v1")

	// Earthquake routes (public)
	v1.GET("/earthquakes", earthquakeHandler.List)
	v1.GET("/earthquakes/:id", earthquakeHandler.GetByID)
	v1.GET("/earthquakes/:id/risk", riskHandler.GetByEarthquakeID)

	// Evacuation routes (public for search, admin for management)
	v1.GET("/evacuation-points/nearest", evacuationHandler.FindNearest)

	// Device registration routes (public)
	v1.POST("/devices/register", deviceHandler.Register)
	v1.DELETE("/devices/unregister", deviceHandler.Unregister)

	// Admin routes (require authentication)
	admin := v1.Group("/evacuation-points", middleware.AuthMiddleware(cfg.JWT.Secret), middleware.AdminMiddleware())
	admin.POST("", evacuationHandler.Create)
	admin.PUT("/:id", evacuationHandler.Update)
	admin.DELETE("/:id", evacuationHandler.Delete)

	return e
}
