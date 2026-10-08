package mongo

import (
	"context"
	"time"

	"go.mongodb.org/mongo-driver/v2/bson"
	mongodb "go.mongodb.org/mongo-driver/v2/mongo"
	"go.mongodb.org/mongo-driver/v2/mongo/options"

	"rentafriend/profiles/internal/domain"
)

type reviewDoc struct {
	ID          bson.ObjectID `bson:"_id,omitempty"`
	BookingID   int           `bson:"booking_id"`
	CompanionID int           `bson:"companion_id"`
	ClientID    int           `bson:"client_id"`
	Rating      int           `bson:"rating"`
	Comment     string        `bson:"comment"`
	CreatedAt   time.Time     `bson:"created_at"`
}

func (d reviewDoc) toDomain() domain.Review {
	return domain.Review{
		ID: d.ID.Hex(), BookingID: d.BookingID, CompanionID: d.CompanionID,
		ClientID: d.ClientID, Rating: d.Rating, Comment: d.Comment, CreatedAt: d.CreatedAt,
	}
}

type ReviewRepository struct{ coll *mongodb.Collection }

func NewReviewRepository(db *mongodb.Database) *ReviewRepository {
	return &ReviewRepository{coll: db.Collection("reviews")}
}

func (r *ReviewRepository) Create(ctx context.Context, rev *domain.Review) error {
	doc := reviewDoc{
		BookingID: rev.BookingID, CompanionID: rev.CompanionID, ClientID: rev.ClientID,
		Rating: rev.Rating, Comment: rev.Comment, CreatedAt: rev.CreatedAt,
	}
	res, err := r.coll.InsertOne(ctx, doc)
	if err != nil {
		return err
	}
	if oid, ok := res.InsertedID.(bson.ObjectID); ok {
		rev.ID = oid.Hex()
	}
	return nil
}

func (r *ReviewRepository) ListByCompanion(ctx context.Context, companionID int) ([]domain.Review, error) {
	cur, err := r.coll.Find(ctx, bson.D{{Key: "companion_id", Value: companionID}},
		options.Find().SetSort(bson.D{{Key: "created_at", Value: -1}}))
	if err != nil {
		return nil, err
	}
	var docs []reviewDoc
	if err := cur.All(ctx, &docs); err != nil {
		return nil, err
	}
	out := make([]domain.Review, 0, len(docs))
	for _, d := range docs {
		out = append(out, d.toDomain())
	}
	return out, nil
}
