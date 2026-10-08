package handler

import (
	"time"

	"rentafriend/core/internal/domain"
)

type registerRequest struct {
	Email    string `json:"email"`
	Password string `json:"password"`
	FullName string `json:"full_name"`
}

type userResponse struct {
	ID       int    `json:"id"`
	Email    string `json:"email"`
	FullName string `json:"full_name"`
	Role     string `json:"role"`
}

type loginRequest struct {
	Email    string `json:"email"`
	Password string `json:"password"`
}

type loginResponse struct {
	Token string `json:"token"`
}

type createBookingRequest struct {
	CompanionID int       `json:"companion_id"`
	ServiceType string    `json:"service_type"`
	BookingDate time.Time `json:"booking_date"`
	Hours       int       `json:"hours"`
}

type bookingResponse struct {
	ID          int       `json:"id"`
	ClientID    int       `json:"client_id"`
	CompanionID int       `json:"companion_id"`
	ServiceType string    `json:"service_type"`
	BookingDate time.Time `json:"booking_date"`
	Hours       int       `json:"hours"`
	Status      string    `json:"status"`
}

func toBookingResponse(b domain.Booking) bookingResponse {
	return bookingResponse{b.ID, b.ClientID, b.CompanionID, b.ServiceType, b.BookingDate, b.Hours, b.Status}
}
