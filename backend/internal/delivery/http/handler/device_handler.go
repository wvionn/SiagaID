package handler

import (
	"github.com/labstack/echo/v4"
	"github.com/siagaid/backend/internal/delivery/http/response"
	"github.com/siagaid/backend/internal/usecase/device"
)

// DeviceHandler handles device registration-related HTTP requests
type DeviceHandler struct {
	registerUseCase *device.RegisterDeviceUseCase
}

// NewDeviceHandler creates a new device handler
func NewDeviceHandler(registerUseCase *device.RegisterDeviceUseCase) *DeviceHandler {
	return &DeviceHandler{
		registerUseCase: registerUseCase,
	}
}

// RegisterRequest represents a device registration request
type RegisterRequest struct {
	FCMToken string `json:"fcm_token"`
}

// Register handles POST /api/v1/devices/register
func (h *DeviceHandler) Register(c echo.Context) error {
	var req RegisterRequest

	if err := c.Bind(&req); err != nil {
		return response.ValidationError(c, "Invalid request body", nil)
	}

	if req.FCMToken == "" {
		return response.ValidationError(c, "fcm_token is required", nil)
	}

	if err := h.registerUseCase.Register(c.Request().Context(), req.FCMToken); err != nil {
		return response.Error(c, err)
	}

	return response.Success(c, map[string]string{"message": "Device registered successfully"})
}

// Unregister handles DELETE /api/v1/devices/unregister
func (h *DeviceHandler) Unregister(c echo.Context) error {
	var req RegisterRequest

	if err := c.Bind(&req); err != nil {
		return response.ValidationError(c, "Invalid request body", nil)
	}

	if req.FCMToken == "" {
		return response.ValidationError(c, "fcm_token is required", nil)
	}

	if err := h.registerUseCase.Unregister(c.Request().Context(), req.FCMToken); err != nil {
		return response.Error(c, err)
	}

	return response.Success(c, map[string]string{"message": "Device unregistered successfully"})
}
