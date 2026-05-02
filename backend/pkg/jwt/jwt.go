package jwt

import (
	"fmt"
	"time"

	"github.com/lestrrat-go/jwx/v2/jwa"
	"github.com/lestrrat-go/jwx/v2/jwt"
)

// Claims represents JWT claims
type Claims struct {
	UserID string
	Role   string
}

// Generate generates a new JWT token
func Generate(secret string, expirationHours int, claims Claims) (string, error) {
	now := time.Now()

	token, err := jwt.NewBuilder().
		IssuedAt(now).
		Expiration(now.Add(time.Duration(expirationHours)*time.Hour)).
		Claim("user_id", claims.UserID).
		Claim("role", claims.Role).
		Build()

	if err != nil {
		return "", fmt.Errorf("failed to build token: %w", err)
	}

	signed, err := jwt.Sign(token, jwt.WithKey(jwa.HS256, []byte(secret)))
	if err != nil {
		return "", fmt.Errorf("failed to sign token: %w", err)
	}

	return string(signed), nil
}

// Validate validates a JWT token and returns the claims
func Validate(secret string, tokenString string) (*Claims, error) {
	token, err := jwt.Parse(
		[]byte(tokenString),
		jwt.WithKey(jwa.HS256, []byte(secret)),
		jwt.WithValidate(true),
	)
	if err != nil {
		return nil, fmt.Errorf("invalid token: %w", err)
	}

	userID, ok := token.Get("user_id")
	if !ok {
		return nil, fmt.Errorf("user_id claim not found")
	}

	role, ok := token.Get("role")
	if !ok {
		return nil, fmt.Errorf("role claim not found")
	}

	return &Claims{
		UserID: userID.(string),
		Role:   role.(string),
	}, nil
}
