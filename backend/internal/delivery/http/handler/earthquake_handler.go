package handler

import (
	"strconv"
	"time"

	"github.com/labstack/echo/v4"
	"github.com/siagaid/backend/internal/delivery/http/response"
	"github.com/siagaid/backend/internal/domain"
	"github.com/siagaid/backend/internal/usecase/earthquake"
)

// EarthquakeHandler handles earthquake-related HTTP requests
type EarthquakeHandler struct {
	listUseCase *earthquake.ListEarthquakeUseCase
	getUseCase  *earthquake.GetEarthquakeUseCase
}

// NewEarthquakeHandler creates a new earthquake handler
func NewEarthquakeHandler(
	listUseCase *earthquake.ListEarthquakeUseCase,
	getUseCase *earthquake.GetEarthquakeUseCase,
) *EarthquakeHandler {
	return &EarthquakeHandler{
		listUseCase: listUseCase,
		getUseCase:  getUseCase,
	}
}

// List handles GET /api/v1/earthquakes
func (h *EarthquakeHandler) List(c echo.Context) error {
	filter := domain.EarthquakeFilter{}

	// Parse query parameters
	if minMag := c.QueryParam("min_magnitude"); minMag != "" {
		val, err := strconv.ParseFloat(minMag, 64)
		if err != nil {
			return response.ValidationError(c, "Invalid min_magnitude", nil)
		}
		filter.MinMagnitude = &val
	}

	if maxMag := c.QueryParam("max_magnitude"); maxMag != "" {
		val, err := strconv.ParseFloat(maxMag, 64)
		if err != nil {
			return response.ValidationError(c, "Invalid max_magnitude", nil)
		}
		filter.MaxMagnitude = &val
	}

	if startTime := c.QueryParam("start_time"); startTime != "" {
		val, err := time.Parse(time.RFC3339, startTime)
		if err != nil {
			return response.ValidationError(c, "Invalid start_time format (use RFC3339)", nil)
		}
		filter.StartTime = &val
	}

	if endTime := c.QueryParam("end_time"); endTime != "" {
		val, err := time.Parse(time.RFC3339, endTime)
		if err != nil {
			return response.ValidationError(c, "Invalid end_time format (use RFC3339)", nil)
		}
		filter.EndTime = &val
	}

	if limit := c.QueryParam("limit"); limit != "" {
		val, err := strconv.Atoi(limit)
		if err != nil || val <= 0 {
			return response.ValidationError(c, "Invalid limit", nil)
		}
		filter.Limit = val
	}

	if offset := c.QueryParam("offset"); offset != "" {
		val, err := strconv.Atoi(offset)
		if err != nil || val < 0 {
			return response.ValidationError(c, "Invalid offset", nil)
		}
		filter.Offset = val
	}

	earthquakes, err := h.listUseCase.Execute(c.Request().Context(), filter)
	if err != nil {
		return response.Error(c, err)
	}

	return response.Success(c, earthquakes)
}

// GetByID handles GET /api/v1/earthquakes/:id
func (h *EarthquakeHandler) GetByID(c echo.Context) error {
	id := c.Param("id")

	earthquake, err := h.getUseCase.Execute(c.Request().Context(), id)
	if err != nil {
		return response.Error(c, err)
	}

	return response.Success(c, earthquake)
}
