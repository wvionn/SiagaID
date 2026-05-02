package handler

import (
	"strconv"

	"github.com/labstack/echo/v4"
	"github.com/siagaid/backend/internal/delivery/http/response"
	"github.com/siagaid/backend/internal/domain"
	"github.com/siagaid/backend/internal/usecase/evacuation"
)

// EvacuationHandler handles evacuation point-related HTTP requests
type EvacuationHandler struct {
	findNearestUseCase *evacuation.FindNearestUseCase
	managePointUseCase *evacuation.ManagePointUseCase
}

// NewEvacuationHandler creates a new evacuation handler
func NewEvacuationHandler(
	findNearestUseCase *evacuation.FindNearestUseCase,
	managePointUseCase *evacuation.ManagePointUseCase,
) *EvacuationHandler {
	return &EvacuationHandler{
		findNearestUseCase: findNearestUseCase,
		managePointUseCase: managePointUseCase,
	}
}

// FindNearest handles GET /api/v1/evacuation-points/nearest
func (h *EvacuationHandler) FindNearest(c echo.Context) error {
	latStr := c.QueryParam("latitude")
	lonStr := c.QueryParam("longitude")

	if latStr == "" || lonStr == "" {
		return response.ValidationError(c, "latitude and longitude are required", nil)
	}

	lat, err := strconv.ParseFloat(latStr, 64)
	if err != nil {
		return response.ValidationError(c, "Invalid latitude", nil)
	}

	lon, err := strconv.ParseFloat(lonStr, 64)
	if err != nil {
		return response.ValidationError(c, "Invalid longitude", nil)
	}

	points, err := h.findNearestUseCase.Execute(c.Request().Context(), lat, lon)
	if err != nil {
		return response.Error(c, err)
	}

	return response.Success(c, points)
}

// Create handles POST /api/v1/evacuation-points
func (h *EvacuationHandler) Create(c echo.Context) error {
	var point domain.EvacuationPoint

	if err := c.Bind(&point); err != nil {
		return response.ValidationError(c, "Invalid request body", nil)
	}

	if err := h.managePointUseCase.Create(c.Request().Context(), &point); err != nil {
		return response.Error(c, err)
	}

	return response.Created(c, point)
}

// Update handles PUT /api/v1/evacuation-points/:id
func (h *EvacuationHandler) Update(c echo.Context) error {
	id := c.Param("id")

	var point domain.EvacuationPoint
	if err := c.Bind(&point); err != nil {
		return response.ValidationError(c, "Invalid request body", nil)
	}

	point.ID = id

	if err := h.managePointUseCase.Update(c.Request().Context(), &point); err != nil {
		return response.Error(c, err)
	}

	return response.Success(c, point)
}

// Delete handles DELETE /api/v1/evacuation-points/:id
func (h *EvacuationHandler) Delete(c echo.Context) error {
	id := c.Param("id")

	if err := h.managePointUseCase.Delete(c.Request().Context(), id); err != nil {
		return response.Error(c, err)
	}

	return response.Success(c, map[string]string{"message": "Evacuation point deleted successfully"})
}
