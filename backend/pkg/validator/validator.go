package validator

import (
	"fmt"
	"regexp"
)

// ValidateCoordinates validates latitude and longitude values
func ValidateCoordinates(lat, lon float64) error {
	if lat < -90 || lat > 90 {
		return fmt.Errorf("latitude must be between -90 and 90, got %f", lat)
	}
	if lon < -180 || lon > 180 {
		return fmt.Errorf("longitude must be between -180 and 180, got %f", lon)
	}
	return nil
}

// ValidateMagnitude validates earthquake magnitude
func ValidateMagnitude(magnitude float64) error {
	if magnitude <= 0 {
		return fmt.Errorf("magnitude must be greater than 0, got %f", magnitude)
	}
	return nil
}

// ValidateDepth validates earthquake depth
func ValidateDepth(depth float64) error {
	if depth < 0 {
		return fmt.Errorf("depth must be non-negative, got %f", depth)
	}
	return nil
}

// ValidateFCMToken validates FCM token format
func ValidateFCMToken(token string) error {
	if token == "" {
		return fmt.Errorf("FCM token cannot be empty")
	}
	// Basic validation - FCM tokens are typically long alphanumeric strings
	if len(token) < 50 {
		return fmt.Errorf("FCM token appears to be invalid (too short)")
	}
	matched, _ := regexp.MatchString(`^[a-zA-Z0-9_-]+$`, token)
	if !matched {
		return fmt.Errorf("FCM token contains invalid characters")
	}
	return nil
}
