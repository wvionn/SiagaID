package device

import (
	"context"
	"fmt"

	"github.com/siagaid/backend/internal/domain"
	"github.com/siagaid/backend/pkg/validator"
)

// RegisterDeviceUseCase handles device registration for push notifications
type RegisterDeviceUseCase struct {
	deviceRepo domain.UserDeviceRepository
}

// NewRegisterDeviceUseCase creates a new register device use case
func NewRegisterDeviceUseCase(deviceRepo domain.UserDeviceRepository) *RegisterDeviceUseCase {
	return &RegisterDeviceUseCase{
		deviceRepo: deviceRepo,
	}
}

// Register registers a device for push notifications
func (uc *RegisterDeviceUseCase) Register(ctx context.Context, fcmToken string) error {
	// Validate FCM token
	if err := validator.ValidateFCMToken(fcmToken); err != nil {
		return fmt.Errorf("invalid FCM token: %w", err)
	}

	device := &domain.UserDevice{
		FCMToken: fcmToken,
	}

	if err := uc.deviceRepo.Create(ctx, device); err != nil {
		return fmt.Errorf("failed to register device: %w", err)
	}

	return nil
}

// Unregister unregisters a device from push notifications
func (uc *RegisterDeviceUseCase) Unregister(ctx context.Context, fcmToken string) error {
	if err := uc.deviceRepo.Delete(ctx, fcmToken); err != nil {
		return fmt.Errorf("failed to unregister device: %w", err)
	}

	return nil
}
