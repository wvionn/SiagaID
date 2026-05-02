package postgres

import (
	"context"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jmoiron/sqlx"
	"github.com/lib/pq"
	"github.com/siagaid/backend/internal/domain"
)

// UserDeviceRepository implements domain.UserDeviceRepository
type UserDeviceRepository struct {
	db *sqlx.DB
}

// NewUserDeviceRepository creates a new user device repository
func NewUserDeviceRepository(db *sqlx.DB) *UserDeviceRepository {
	return &UserDeviceRepository{db: db}
}

// Create creates a new user device record or updates if exists
func (r *UserDeviceRepository) Create(ctx context.Context, device *domain.UserDevice) error {
	device.ID = uuid.New().String()
	device.RegisteredAt = time.Now()
	device.UpdatedAt = time.Now()

	query := `
		INSERT INTO user_devices (id, fcm_token, registered_at, updated_at)
		VALUES ($1, $2, $3, $4)
		ON CONFLICT (fcm_token) DO UPDATE SET updated_at = $4
	`

	_, err := r.db.ExecContext(ctx, query,
		device.ID,
		device.FCMToken,
		device.RegisteredAt,
		device.UpdatedAt,
	)

	if err != nil {
		return fmt.Errorf("failed to create user device: %w", err)
	}

	return nil
}

// Delete deletes a user device by FCM token
func (r *UserDeviceRepository) Delete(ctx context.Context, fcmToken string) error {
	query := `DELETE FROM user_devices WHERE fcm_token = $1`

	result, err := r.db.ExecContext(ctx, query, fcmToken)
	if err != nil {
		return fmt.Errorf("failed to delete user device: %w", err)
	}

	rowsAffected, err := result.RowsAffected()
	if err != nil {
		return fmt.Errorf("failed to get rows affected: %w", err)
	}

	if rowsAffected == 0 {
		return domain.ErrNotFound
	}

	return nil
}

// GetAll retrieves all user devices
func (r *UserDeviceRepository) GetAll(ctx context.Context) ([]*domain.UserDevice, error) {
	query := `
		SELECT id, fcm_token, registered_at, updated_at
		FROM user_devices
		ORDER BY registered_at DESC
	`

	var devices []*domain.UserDevice
	err := r.db.SelectContext(ctx, &devices, query)
	if err != nil {
		return nil, fmt.Errorf("failed to get all user devices: %w", err)
	}

	return devices, nil
}

// DeleteInvalidTokens deletes multiple invalid FCM tokens
func (r *UserDeviceRepository) DeleteInvalidTokens(ctx context.Context, tokens []string) error {
	if len(tokens) == 0 {
		return nil
	}

	query := `DELETE FROM user_devices WHERE fcm_token = ANY($1)`

	_, err := r.db.ExecContext(ctx, query, pq.Array(tokens))
	if err != nil {
		return fmt.Errorf("failed to delete invalid tokens: %w", err)
	}

	return nil
}
