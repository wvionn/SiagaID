package domain

import (
	"context"
	"time"
)

// UserDevice represents a registered mobile device for push notifications
type UserDevice struct {
	ID           string    `json:"id" db:"id"`
	FCMToken     string    `json:"fcm_token" db:"fcm_token"`
	RegisteredAt time.Time `json:"registered_at" db:"registered_at"`
	UpdatedAt    time.Time `json:"updated_at" db:"updated_at"`
}

// UserDeviceRepository defines the interface for user device data access
type UserDeviceRepository interface {
	Create(ctx context.Context, device *UserDevice) error
	Delete(ctx context.Context, fcmToken string) error
	GetAll(ctx context.Context) ([]*UserDevice, error)
	DeleteInvalidTokens(ctx context.Context, tokens []string) error
}
