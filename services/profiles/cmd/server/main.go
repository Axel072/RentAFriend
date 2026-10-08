package main

import (
	"context"
	"log"
	"net/http"
	"time"

	"rentafriend/profiles/internal/config"
	"rentafriend/profiles/internal/handler/graphql"
	"rentafriend/profiles/internal/repository/mongo"
	"rentafriend/profiles/internal/service"
)

func main() {
	cfg, err := config.Load()
	if err != nil {
		log.Fatal(err)
	}
	client, err := mongo.Connect(context.Background(), cfg.MongoURI, 30, 2*time.Second)
	if err != nil {
		log.Fatal(err)
	}
	defer client.Disconnect(context.Background())
	db := client.Database(cfg.MongoDB)

	companionRepo := mongo.NewCompanionRepository(db)
	reviewRepo := mongo.NewReviewRepository(db)

	companionSvc := service.NewCompanionService(companionRepo)
	reviewSvc := service.NewReviewService(companionRepo, reviewRepo)

	schema, err := graphql.NewSchema(companionSvc, reviewSvc)
	if err != nil {
		log.Fatal(err)
	}
	router := graphql.NewRouter(graphql.NewHandler(schema), cfg.JWTSecret)

	log.Printf("profiles service listening on :%s", cfg.Port)
	log.Fatal(http.ListenAndServe(":"+cfg.Port, router))
}
