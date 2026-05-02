package handler

import (
	"context"
	"net/http"
	"time"

	"github.com/jmoiron/sqlx"
	"github.com/labstack/echo/v4"
)

// HealthHandler handles health check requests
type HealthHandler struct {
	db *sqlx.DB
}

// NewHealthHandler creates a new health handler
func NewHealthHandler(db *sqlx.DB) *HealthHandler {
	return &HealthHandler{
		db: db,
	}
}

// HealthResponse represents the health check response
type HealthResponse struct {
	Status     string                 `json:"status"`
	Timestamp  string                 `json:"timestamp"`
	Components map[string]interface{} `json:"components"`
	Version    string                 `json:"version"`
}

// Check handles GET /health
func (h *HealthHandler) Check(c echo.Context) error {
	ctx, cancel := context.WithTimeout(c.Request().Context(), 5*time.Second)
	defer cancel()

	components := make(map[string]interface{})

	// Check database
	dbStatus := "healthy"
	dbLatency := int64(0)

	start := time.Now()
	if err := h.db.PingContext(ctx); err != nil {
		dbStatus = "unhealthy"
	} else {
		dbLatency = time.Since(start).Milliseconds()
	}

	components["database"] = map[string]interface{}{
		"status":     dbStatus,
		"latency_ms": dbLatency,
	}

	// Overall status
	overallStatus := "healthy"
	statusCode := http.StatusOK

	if dbStatus != "healthy" {
		overallStatus = "unhealthy"
		statusCode = http.StatusServiceUnavailable
	}

	response := HealthResponse{
		Status:     overallStatus,
		Timestamp:  time.Now().Format(time.RFC3339),
		Components: components,
		Version:    "1.0.0",
	}

	return c.JSON(statusCode, response)
}
