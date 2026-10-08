package service

import (
	"context"
	"errors"
	"strings"
	"time"

	"rentafriend/profiles/internal/domain"
)

type ReviewService struct {
	companions domain.CompanionRepository
	reviews    domain.ReviewRepository
}

func NewReviewService(c domain.CompanionRepository, r domain.ReviewRepository) *ReviewService {
	return &ReviewService{companions: c, reviews: r}
}

func (s *ReviewService) Create(ctx context.Context, clientID, bookingID, companionID, rating int, comment string) (*domain.Review, error) {
	if clientID <= 0 || bookingID <= 0 || companionID <= 0 || rating < 1 || rating > 5 {
		return nil, domain.ErrInvalidInput
	}
	if _, err := s.companions.FindByUserID(ctx, companionID); errors.Is(err, domain.ErrNotFound) {
		return nil, domain.ErrCompanionNotFound
	} else if err != nil {
		return nil, err
	}
	rev := &domain.Review{
		BookingID: bookingID, CompanionID: companionID, ClientID: clientID,
		Rating: rating, Comment: strings.TrimSpace(comment), CreatedAt: time.Now().UTC(),
	}
	if err := s.reviews.Create(ctx, rev); err != nil {
		return nil, err
	}
	return rev, nil
}

func (s *ReviewService) ListByCompanion(ctx context.Context, companionID int) ([]domain.Review, error) {
	if companionID <= 0 {
		return nil, domain.ErrInvalidInput
	}
	return s.reviews.ListByCompanion(ctx, companionID)
}
