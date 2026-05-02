package handler

import (
	"github.com/labstack/echo/v4"
	"github.com/siagaid/backend/internal/delivery/http/response"
	"github.com/siagaid/backend/internal/usecase/risk"
)

// RiskHandler handles risk assessment-related HTTP requests
type RiskHandler struct {
	getRiskUseCase *risk.GetRiskUseCase
}

// NewRiskHandler creates a new risk handler
func NewRiskHandler(getRiskUseCase *risk.GetRiskUseCase) *RiskHandler {
	return &RiskHandler{
		getRiskUseCase: getRiskUseCase,
	}
}

// GetByEarthquakeID handles GET /api/v1/earthquakes/:id/risk
func (h *RiskHandler) GetByEarthquakeID(c echo.Context) error {
	earthquakeID := c.Param("id")

	assessment, err := h.getRiskUseCase.Execute(c.Request().Context(), earthquakeID)
	if err != nil {
		return response.Error(c, err)
	}

	return response.Success(c, assessment)
}
