package response

import (
	"net/http"

	"github.com/labstack/echo/v4"
	"github.com/siagaid/backend/internal/domain"
)

// ErrorResponse represents an error response
type ErrorResponse struct {
	Error ErrorDetail `json:"error"`
}

// ErrorDetail contains error details
type ErrorDetail struct {
	Code    string      `json:"code"`
	Message string      `json:"message"`
	Details interface{} `json:"details,omitempty"`
}

// SuccessResponse represents a success response
type SuccessResponse struct {
	Data interface{} `json:"data"`
}

// Success sends a success response
func Success(c echo.Context, data interface{}) error {
	return c.JSON(http.StatusOK, SuccessResponse{Data: data})
}

// Created sends a created response
func Created(c echo.Context, data interface{}) error {
	return c.JSON(http.StatusCreated, SuccessResponse{Data: data})
}

// Error sends an error response based on the error type
func Error(c echo.Context, err error) error {
	switch err {
	case domain.ErrNotFound:
		return c.JSON(http.StatusNotFound, ErrorResponse{
			Error: ErrorDetail{
				Code:    "NOT_FOUND",
				Message: "Resource not found",
			},
		})
	case domain.ErrDuplicate:
		return c.JSON(http.StatusConflict, ErrorResponse{
			Error: ErrorDetail{
				Code:    "DUPLICATE",
				Message: "Resource already exists",
			},
		})
	case domain.ErrInvalidInput:
		return c.JSON(http.StatusBadRequest, ErrorResponse{
			Error: ErrorDetail{
				Code:    "INVALID_INPUT",
				Message: "Invalid input provided",
			},
		})
	case domain.ErrUnauthorized:
		return c.JSON(http.StatusUnauthorized, ErrorResponse{
			Error: ErrorDetail{
				Code:    "UNAUTHORIZED",
				Message: "Authentication required",
			},
		})
	case domain.ErrForbidden:
		return c.JSON(http.StatusForbidden, ErrorResponse{
			Error: ErrorDetail{
				Code:    "FORBIDDEN",
				Message: "Access forbidden",
			},
		})
	default:
		return c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error: ErrorDetail{
				Code:    "INTERNAL_ERROR",
				Message: "Internal server error",
			},
		})
	}
}

// ValidationError sends a validation error response
func ValidationError(c echo.Context, message string, details interface{}) error {
	return c.JSON(http.StatusBadRequest, ErrorResponse{
		Error: ErrorDetail{
			Code:    "VALIDATION_ERROR",
			Message: message,
			Details: details,
		},
	})
}
