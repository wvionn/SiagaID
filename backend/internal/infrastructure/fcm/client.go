package fcm

import (
	"context"
	"fmt"

	firebase "firebase.google.com/go/v4"
	"firebase.google.com/go/v4/messaging"
	"google.golang.org/api/option"
)

// Client represents a Firebase Cloud Messaging client
type Client struct {
	messagingClient *messaging.Client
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

// NewClient creates a new FCM client
func NewClient(ctx context.Context, credentialsPath string) (*Client, error) {
	opt := option.WithCredentialsFile(credentialsPath)
	app, err := firebase.NewApp(ctx, nil, opt)
	if err != nil {
		return nil, fmt.Errorf("failed to initialize Firebase app: %w", err)
	}

	messagingClient, err := app.Messaging(ctx)
	if err != nil {
		return nil, fmt.Errorf("failed to initialize FCM client: %w", err)
	}

	return &Client{
		messagingClient: messagingClient,
	}, nil
}

// SendNotification sends push notifications to multiple devices
func (c *Client) SendNotification(ctx context.Context, tokens []string, payload NotificationPayload) (*FCMResponse, error) {
	if len(tokens) == 0 {
		return &FCMResponse{}, nil
	}

	response := &FCMResponse{
		InvalidTokens: []string{},
	}

	// Batch tokens (max 500 per batch as per FCM limits)
	batchSize := 500
	for i := 0; i < len(tokens); i += batchSize {
		end := i + batchSize
		if end > len(tokens) {
			end = len(tokens)
		}

		batch := tokens[i:end]
		batchResp, err := c.sendBatch(ctx, batch, payload)
		if err != nil {
			return nil, fmt.Errorf("failed to send batch: %w", err)
		}

		response.SuccessCount += batchResp.SuccessCount
		response.FailureCount += batchResp.FailureCount
		response.InvalidTokens = append(response.InvalidTokens, batchResp.InvalidTokens...)
	}

	return response, nil
}

// sendBatch sends notifications to a batch of tokens
func (c *Client) sendBatch(ctx context.Context, tokens []string, payload NotificationPayload) (*FCMResponse, error) {
	message := &messaging.MulticastMessage{
		Notification: &messaging.Notification{
			Title: payload.Title,
			Body:  payload.Body,
		},
		Data:   payload.Data,
		Tokens: tokens,
	}

	br, err := c.messagingClient.SendEachForMulticast(ctx, message)
	if err != nil {
		return nil, fmt.Errorf("failed to send multicast message: %w", err)
	}

	response := &FCMResponse{
		SuccessCount:  br.SuccessCount,
		FailureCount:  br.FailureCount,
		InvalidTokens: []string{},
	}

	// Collect invalid tokens
	for idx, resp := range br.Responses {
		if !resp.Success && isInvalidToken(resp.Error) {
			response.InvalidTokens = append(response.InvalidTokens, tokens[idx])
		}
	}

	return response, nil
}

// isInvalidToken checks if the error indicates an invalid token
func isInvalidToken(err error) bool {
	if err == nil {
		return false
	}

	errMsg := err.Error()
	return contains(errMsg, "registration-token-not-registered") ||
		contains(errMsg, "invalid-registration-token") ||
		contains(errMsg, "invalid-argument")
}

// contains checks if a string contains a substring
func contains(s, substr string) bool {
	return len(s) >= len(substr) && (s == substr || len(s) > len(substr) &&
		(s[:len(substr)] == substr || s[len(s)-len(substr):] == substr ||
			len(s) > len(substr) && findSubstring(s, substr)))
}

func findSubstring(s, substr string) bool {
	for i := 0; i <= len(s)-len(substr); i++ {
		if s[i:i+len(substr)] == substr {
			return true
		}
	}
	return false
}
