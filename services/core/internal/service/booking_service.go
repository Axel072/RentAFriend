package service

import (
	"context"
	"errors"
	"strings"
	"time"

	"rentafriend/core/internal/domain"
)

type BookingService struct {
	users    domain.UserRepository
	bookings domain.BookingRepository
}

func NewBookingService(users domain.UserRepository, bookings domain.BookingRepository) *BookingService {
	return &BookingService{users: users, bookings: bookings}
}

func (s *BookingService) Create(ctx context.Context, clientID, companionID int, serviceType string, date time.Time, hours int) (*domain.Booking, error) {
	serviceType = strings.TrimSpace(serviceType)
	if companionID <= 0 || serviceType == "" || hours <= 0 || date.IsZero() {
		return nil, domain.ErrInvalidInput
	}
	companion, err := s.users.FindByID(ctx, companionID)
	if errors.Is(err, domain.ErrNotFound) || (err == nil && companion.Role != domain.RoleCompanion) {
		return nil, domain.ErrCompanionNotFound
	}
	if err != nil {
		return nil, err
	}
	b := &domain.Booking{
		ClientID: clientID, CompanionID: companionID,
		ServiceType: serviceType, BookingDate: date, Hours: hours,
	}
	if err := s.bookings.Create(ctx, b); err != nil {
		return nil, err
	}
	return b, nil
}

func (s *BookingService) ListByClient(ctx context.Context, clientID int) ([]domain.Booking, error) {
	return s.bookings.ListByClient(ctx, clientID)
}
