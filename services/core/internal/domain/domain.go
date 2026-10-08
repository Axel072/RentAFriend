package domain

import (
	"context"
	"errors"
	"time"
)

const (
	RoleClient    = "client"
	RoleCompanion = "companion"
)

var (
	ErrInvalidInput       = errors.New("invalid input")
	ErrEmailTaken         = errors.New("email already registered")
	ErrInvalidCredentials = errors.New("invalid credentials")
	ErrCompanionNotFound  = errors.New("companion not found")
	ErrNotFound           = errors.New("not found")
)

type User struct {
	ID           int
	Email        string
	PasswordHash string
	FullName     string
	Role         string
	CreatedAt    time.Time
}

type Booking struct {
	ID          int
	ClientID    int
	CompanionID int
	ServiceType string
	BookingDate time.Time
	Hours       int
	Status      string
	CreatedAt   time.Time
}

type UserRepository interface {
	Create(ctx context.Context, u *User) error
	FindByEmail(ctx context.Context, email string) (*User, error)
	FindByID(ctx context.Context, id int) (*User, error)
}

type BookingRepository interface {
	Create(ctx context.Context, b *Booking) error
	ListByClient(ctx context.Context, clientID int) ([]Booking, error)
}
