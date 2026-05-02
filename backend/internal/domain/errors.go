package domain

import "errors"

var (
	// ErrNotFound indicates that a requested resource was not found
	ErrNotFound = errors.New("resource not found")

	// ErrDuplicate indicates that a resource already exists
	ErrDuplicate = errors.New("resource already exists")

	// ErrInvalidInput indicates that the provided input is invalid
	ErrInvalidInput = errors.New("invalid input")

	// ErrUnauthorized indicates that the request is not authorized
	ErrUnauthorized = errors.New("unauthorized")

	// ErrForbidden indicates that the request is forbidden
	ErrForbidden = errors.New("forbidden")

	// ErrInternal indicates an internal server error
	ErrInternal = errors.New("internal server error")

	// ErrExternalService indicates an external service error
	ErrExternalService = errors.New("external service error")
)
