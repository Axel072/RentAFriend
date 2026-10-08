package mongo

import (
	"context"
	"fmt"
	"log"
	"time"

	mongodb "go.mongodb.org/mongo-driver/v2/mongo"
	"go.mongodb.org/mongo-driver/v2/mongo/options"
)

func Connect(ctx context.Context, uri string, attempts int, delay time.Duration) (*mongodb.Client, error) {
	var lastErr error
	for i := 1; i <= attempts; i++ {
		client, err := mongodb.Connect(options.Client().ApplyURI(uri))
		if err == nil {
			pingCtx, cancel := context.WithTimeout(ctx, 3*time.Second)
			err = client.Ping(pingCtx, nil)
			cancel()
			if err == nil {
				return client, nil
			}
			_ = client.Disconnect(ctx)
		}
		lastErr = err
		log.Printf("mongodb not ready (attempt %d/%d): %v", i, attempts, err)
		time.Sleep(delay)
	}
	return nil, fmt.Errorf("could not connect to mongodb: %w", lastErr)
}
