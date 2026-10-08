package config

import (
	"fmt"
	"os"
)

type Config struct {
	Port      string
	JWTSecret string
	MongoURI  string
	MongoDB   string
}

func Load() (Config, error) {
	cfg := Config{
		Port:      os.Getenv("PORT"),
		JWTSecret: os.Getenv("JWT_SECRET"),
		MongoURI:  os.Getenv("MONGO_URI"),
		MongoDB:   os.Getenv("MONGO_DB"),
	}
	if cfg.Port == "" {
		cfg.Port = "8081"
	}
	if cfg.JWTSecret == "" {
		return Config{}, fmt.Errorf("JWT_SECRET is required")
	}
	if cfg.MongoURI == "" {
		return Config{}, fmt.Errorf("MONGO_URI is required")
	}
	if cfg.MongoDB == "" {
		return Config{}, fmt.Errorf("MONGO_DB is required")
	}
	return cfg, nil
}
