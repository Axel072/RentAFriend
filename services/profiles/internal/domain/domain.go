package domain

import (
	"context"
	"errors"
	"time"
)

var (
	ErrInvalidInput      = errors.New("invalid input")
	ErrCompanionNotFound = errors.New("companion not found")
	ErrNotFound          = errors.New("not found")
)

type Companion struct {
	UserID     int
	Name       string
	Bio        string
	Languages  []string
	City       string
	Services   []string
	HourlyRate int
}

type Review struct {
	ID          string
	BookingID   int
	CompanionID int
	ClientID    int
	Rating      int
	Comment     string
	CreatedAt   time.Time
}

type CompanionRepository interface {
	List(ctx context.Context, service string) ([]Companion, error)
	FindByUserID(ctx context.Context, userID int) (*Companion, error)
}

type ReviewRepository interface {
	Create(ctx context.Context, r *Review) error
	ListByCompanion(ctx context.Context, companionID int) ([]Review, error)
}
