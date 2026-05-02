package notification

import (
	"context"
	"fmt"

	"github.com/siagaid/backend/internal/domain"
	"github.com/siagaid/backend/pkg/logger"
)

// FCMClient defines the interface for FCM client
type FCMClient interface {
	SendNotification(ctx context.Context, tokens []string, payload NotificationPayload) (*FCMResponse, error)
}

// NotificationPayload represents the notification data
type NotificationPayload struct {
	Title string
	Body  string
	Data  map[string]string
}

// FCMResponse represents the response from FCM
type FCMResponse struct {
	SuccessCount  int
	FailureCount  int
	InvalidTokens []string
}

// SendNotificationUseCase handles sending push notifications
type SendNotificationUseCase struct {
	deviceRepo domain.UserDeviceRepository
	fcmClient  FCMClient
	logger     logger.Logger
}

// NewSendNotificationUseCase creates a new send notification use case
func NewSendNotificationUseCase(
	deviceRepo domain.UserDeviceRepository,
	fcmClient FCMClient,
) *SendNotificationUseCase {
	return &SendNotificationUseCase{
		deviceRepo: deviceRepo,
		fcmClient:  fcmClient,
		logger:     logger.GetLogger("send_notification_usecase"),
	}
}

// SendEarthquakeNotification sends earthquake notification to all registered devices
func (uc *SendNotificationUseCase) SendEarthquakeNotification(ctx context.Context, earthquake *domain.Earthquake, riskLevel domain.RiskLevel) error {
	// Get all registered devices
	devices, err := uc.deviceRepo.GetAll(ctx)
	if err != nil {
		return fmt.Errorf("failed to get devices: %w", err)
	}

	if len(devices) == 0 {
		uc.logger.Info().Msg("No devices registered for notifications")
		return nil
	}

	// Extract FCM tokens
	tokens := make([]string, len(devices))
	for i, device := range devices {
		tokens[i] = device.FCMToken
	}

	// Build notification payload
	payload := NotificationPayload{
		Title: fmt.Sprintf("Gempa M%.1f - %s", earthquake.Magnitude, earthquake.Location),
		Body:  fmt.Sprintf("Kedalaman: %.0f km, Waktu: %s", earthquake.Depth, earthquake.Timestamp.Format("15:04 WIB")),
		Data: map[string]string{
			"earthquake_id": earthquake.ID,
			"magnitude":     fmt.Sprintf("%.1f", earthquake.Magnitude),
			"location":      earthquake.Location,
			"risk_level":    string(riskLevel),
		},
	}

	uc.logger.Info().
		Int("device_count", len(tokens)).
		Str("earthquake_id", earthquake.ID).
		Msg("Sending earthquake notification")

	// Send notification
	response, err := uc.fcmClient.SendNotification(ctx, tokens, payload)
	if err != nil {
		uc.logger.Error().Err(err).Msg("Failed to send notification")
		return fmt.Errorf("failed to send notification: %w", err)
	}

	uc.logger.Info().
		Int("success_count", response.SuccessCount).
		Int("failure_count", response.FailureCount).
		Int("invalid_tokens", len(response.InvalidTokens)).
		Msg("Notification sent")

	// Remove invalid tokens
	if len(response.InvalidTokens) > 0 {
		if err := uc.deviceRepo.DeleteInvalidTokens(ctx, response.InvalidTokens); err != nil {
			uc.logger.Error().Err(err).Msg("Failed to delete invalid tokens")
		} else {
			uc.logger.Info().Int("count", len(response.InvalidTokens)).Msg("Deleted invalid tokens")
		}
	}

	return nil
}
