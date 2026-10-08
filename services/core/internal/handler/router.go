package handler

import (
	"net/http"

	"rentafriend/core/internal/middleware"
)

func NewRouter(auth *AuthHandler, bookings *BookingHandler, jwtSecret string) http.Handler {
	requireAuth := middleware.Auth(jwtSecret)
	mux := http.NewServeMux()
	mux.HandleFunc("GET /health", func(w http.ResponseWriter, _ *http.Request) {
		writeJSON(w, http.StatusOK, map[string]string{"service": "core", "status": "ok"})
	})
	mux.HandleFunc("POST /auth/register", auth.Register)
	mux.HandleFunc("POST /auth/login", auth.Login)
	mux.Handle("POST /bookings", requireAuth(http.HandlerFunc(bookings.Create)))
	mux.Handle("GET /bookings", requireAuth(http.HandlerFunc(bookings.List)))
	return middleware.CORS(mux)
}
