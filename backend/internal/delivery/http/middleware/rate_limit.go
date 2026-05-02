package middleware

import (
	"net/http"
	"sync"
	"time"

	"github.com/labstack/echo/v4"
)

// RateLimiter implements a simple in-memory rate limiter
type RateLimiter struct {
	requests map[string]*clientRequests
	mu       sync.RWMutex
	limit    int
	window   time.Duration
}

type clientRequests struct {
	count     int
	resetTime time.Time
}

// NewRateLimiter creates a new rate limiter
func NewRateLimiter(requestsPerMinute int) *RateLimiter {
	rl := &RateLimiter{
		requests: make(map[string]*clientRequests),
		limit:    requestsPerMinute,
		window:   time.Minute,
	}

	// Cleanup expired entries every minute
	go rl.cleanup()

	return rl
}

// Middleware returns an Echo middleware function
func (rl *RateLimiter) Middleware() echo.MiddlewareFunc {
	return func(next echo.HandlerFunc) echo.HandlerFunc {
		return func(c echo.Context) error {
			clientIP := c.RealIP()

			if !rl.allow(clientIP) {
				c.Response().Header().Set("X-RateLimit-Limit", string(rune(rl.limit)))
				c.Response().Header().Set("X-RateLimit-Remaining", "0")

				return c.JSON(http.StatusTooManyRequests, map[string]interface{}{
					"error": map[string]string{
						"code":    "RATE_LIMIT_EXCEEDED",
						"message": "Too many requests",
					},
				})
			}

			remaining := rl.getRemaining(clientIP)
			c.Response().Header().Set("X-RateLimit-Limit", string(rune(rl.limit)))
			c.Response().Header().Set("X-RateLimit-Remaining", string(rune(remaining)))

			return next(c)
		}
	}
}

// allow checks if a request from the client is allowed
func (rl *RateLimiter) allow(clientIP string) bool {
	rl.mu.Lock()
	defer rl.mu.Unlock()

	now := time.Now()

	client, exists := rl.requests[clientIP]
	if !exists || now.After(client.resetTime) {
		rl.requests[clientIP] = &clientRequests{
			count:     1,
			resetTime: now.Add(rl.window),
		}
		return true
	}

	if client.count >= rl.limit {
		return false
	}

	client.count++
	return true
}

// getRemaining returns the remaining requests for a client
func (rl *RateLimiter) getRemaining(clientIP string) int {
	rl.mu.RLock()
	defer rl.mu.RUnlock()

	client, exists := rl.requests[clientIP]
	if !exists {
		return rl.limit
	}

	if time.Now().After(client.resetTime) {
		return rl.limit
	}

	remaining := rl.limit - client.count
	if remaining < 0 {
		return 0
	}

	return remaining
}

// cleanup removes expired entries
func (rl *RateLimiter) cleanup() {
	ticker := time.NewTicker(time.Minute)
	defer ticker.Stop()

	for range ticker.C {
		rl.mu.Lock()
		now := time.Now()
		for ip, client := range rl.requests {
			if now.After(client.resetTime) {
				delete(rl.requests, ip)
			}
		}
		rl.mu.Unlock()
	}
}
