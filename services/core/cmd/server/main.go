package main

import (
	"context"
	"log"
	"net/http"
	"time"

	"rentafriend/core/internal/config"
	"rentafriend/core/internal/handler"
	"rentafriend/core/internal/repository/postgres"
	"rentafriend/core/internal/service"
)

func main() {
	cfg, err := config.Load()
	if err != nil {
		log.Fatal(err)
	}
	pool, err := postgres.Connect(context.Background(), cfg.DatabaseURL, 30, 2*time.Second)
	if err != nil {
		log.Fatal(err)
	}
	defer pool.Close()

	if err := postgres.Migrate(context.Background(), pool); err != nil {
		log.Fatal(err)
	}

	userRepo := postgres.NewUserRepository(pool)
	bookingRepo := postgres.NewBookingRepository(pool)

	authSvc := service.NewAuthService(userRepo, cfg.JWTSecret)
	bookingSvc := service.NewBookingService(userRepo, bookingRepo)

	router := handler.NewRouter(handler.NewAuthHandler(authSvc), handler.NewBookingHandler(bookingSvc), cfg.JWTSecret)

	log.Printf("core service listening on :%s", cfg.Port)
	log.Fatal(http.ListenAndServe(":"+cfg.Port, router))
}
