package handler

import (
	"net/http"

	"rentafriend/core/internal/middleware"
	"rentafriend/core/internal/service"
)

type BookingHandler struct{ bookings *service.BookingService }

func NewBookingHandler(b *service.BookingService) *BookingHandler { return &BookingHandler{bookings: b} }

func (h *BookingHandler) Create(w http.ResponseWriter, r *http.Request) {
	clientID, _ := middleware.UserIDFromContext(r.Context())
	var req createBookingRequest
	if err := decode(r, &req); err != nil {
		writeError(w, err)
		return
	}
	b, err := h.bookings.Create(r.Context(), clientID, req.CompanionID, req.ServiceType, req.BookingDate, req.Hours)
	if err != nil {
		writeError(w, err)
		return
	}
	writeJSON(w, http.StatusCreated, toBookingResponse(*b))
}

func (h *BookingHandler) List(w http.ResponseWriter, r *http.Request) {
	clientID, _ := middleware.UserIDFromContext(r.Context())
	list, err := h.bookings.ListByClient(r.Context(), clientID)
	if err != nil {
		writeError(w, err)
		return
	}
	out := make([]bookingResponse, 0, len(list))
	for _, b := range list {
		out = append(out, toBookingResponse(b))
	}
	writeJSON(w, http.StatusOK, out)
}
