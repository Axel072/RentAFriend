package mongo

import (
	"context"
	"errors"

	"go.mongodb.org/mongo-driver/v2/bson"
	mongodb "go.mongodb.org/mongo-driver/v2/mongo"

	"rentafriend/profiles/internal/domain"
)

type companionDoc struct {
	UserID     int      `bson:"user_id"`
	Name       string   `bson:"name"`
	Bio        string   `bson:"bio"`
	Languages  []string `bson:"languages"`
	City       string   `bson:"city"`
	Services   []string `bson:"services"`
	HourlyRate int      `bson:"hourly_rate"`
}

func (d companionDoc) toDomain() domain.Companion {
	langs, services := d.Languages, d.Services
	if langs == nil {
		langs = []string{}
	}
	if services == nil {
		services = []string{}
	}
	return domain.Companion{
		UserID: d.UserID, Name: d.Name, Bio: d.Bio, Languages: langs,
		City: d.City, Services: services, HourlyRate: d.HourlyRate,
	}
}

type CompanionRepository struct{ coll *mongodb.Collection }

func NewCompanionRepository(db *mongodb.Database) *CompanionRepository {
	return &CompanionRepository{coll: db.Collection("companions")}
}

func (r *CompanionRepository) List(ctx context.Context, service string) ([]domain.Companion, error) {
	filter := bson.D{}
	if service != "" {
		filter = bson.D{{Key: "services", Value: service}}
	}
	cur, err := r.coll.Find(ctx, filter)
	if err != nil {
		return nil, err
	}
	var docs []companionDoc
	if err := cur.All(ctx, &docs); err != nil {
		return nil, err
	}
	out := make([]domain.Companion, 0, len(docs))
	for _, d := range docs {
		out = append(out, d.toDomain())
	}
	return out, nil
}

func (r *CompanionRepository) FindByUserID(ctx context.Context, userID int) (*domain.Companion, error) {
	var d companionDoc
	err := r.coll.FindOne(ctx, bson.D{{Key: "user_id", Value: userID}}).Decode(&d)
	if errors.Is(err, mongodb.ErrNoDocuments) {
		return nil, domain.ErrNotFound
	}
	if err != nil {
		return nil, err
	}
	c := d.toDomain()
	return &c, nil
}
