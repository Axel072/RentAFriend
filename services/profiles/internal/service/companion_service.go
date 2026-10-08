package service

import (
	"context"
	"strings"

	"rentafriend/profiles/internal/domain"
)

type CompanionService struct{ companions domain.CompanionRepository }

func NewCompanionService(c domain.CompanionRepository) *CompanionService {
	return &CompanionService{companions: c}
}

func (s *CompanionService) List(ctx context.Context, service string) ([]domain.Companion, error) {
	return s.companions.List(ctx, strings.TrimSpace(service))
}
