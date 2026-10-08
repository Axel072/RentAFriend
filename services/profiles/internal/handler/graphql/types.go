package graphql

import (
	"time"

	"rentafriend/profiles/internal/domain"
)

type companionDTO struct {
	UserID     int      `json:"userId"`
	Name       string   `json:"name"`
	Bio        string   `json:"bio"`
	Languages  []string `json:"languages"`
	City       string   `json:"city"`
	Services   []string `json:"services"`
	HourlyRate int      `json:"hourlyRate"`
}

type reviewDTO struct {
	ID          string `json:"id"`
	BookingID   int    `json:"bookingId"`
	CompanionID int    `json:"companionId"`
	ClientID    int    `json:"clientId"`
	Rating      int    `json:"rating"`
	Comment     string `json:"comment"`
	CreatedAt   string `json:"createdAt"`
}

func toCompanionDTO(c domain.Companion) companionDTO {
	return companionDTO{c.UserID, c.Name, c.Bio, c.Languages, c.City, c.Services, c.HourlyRate}
}

func toReviewDTO(r domain.Review) reviewDTO {
	return reviewDTO{r.ID, r.BookingID, r.CompanionID, r.ClientID, r.Rating, r.Comment, r.CreatedAt.Format(time.RFC3339)}
}
