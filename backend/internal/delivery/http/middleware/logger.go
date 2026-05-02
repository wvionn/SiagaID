package middleware

import (
	"time"

	"github.com/labstack/echo/v4"
	"github.com/siagaid/backend/pkg/logger"
)

// LoggerMiddleware creates a request logging middleware
func LoggerMiddleware() echo.MiddlewareFunc {
	log := logger.GetLogger("http")

	return func(next echo.HandlerFunc) echo.HandlerFunc {
		return func(c echo.Context) error {
			start := time.Now()

			err := next(c)

			duration := time.Since(start)

			log.Info().
				Str("method", c.Request().Method).
				Str("path", c.Request().URL.Path).
				Int("status", c.Response().Status).
				Dur("duration_ms", duration).
				Str("remote_ip", c.RealIP()).
				Msg("HTTP request")

			return err
		}
	}
}
