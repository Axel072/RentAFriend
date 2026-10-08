package graphql

import (
	"errors"
	"log"

	gql "github.com/graphql-go/graphql"

	"rentafriend/profiles/internal/domain"
	"rentafriend/profiles/internal/middleware"
	"rentafriend/profiles/internal/service"
)

var companionType = gql.NewObject(gql.ObjectConfig{
	Name: "Companion",
	Fields: gql.Fields{
		"userId":     &gql.Field{Type: gql.NewNonNull(gql.Int)},
		"name":       &gql.Field{Type: gql.NewNonNull(gql.String)},
		"bio":        &gql.Field{Type: gql.String},
		"languages":  &gql.Field{Type: gql.NewNonNull(gql.NewList(gql.NewNonNull(gql.String)))},
		"city":       &gql.Field{Type: gql.String},
		"services":   &gql.Field{Type: gql.NewNonNull(gql.NewList(gql.NewNonNull(gql.String)))},
		"hourlyRate": &gql.Field{Type: gql.NewNonNull(gql.Int)},
	},
})

var reviewType = gql.NewObject(gql.ObjectConfig{
	Name: "Review",
	Fields: gql.Fields{
		"id":          &gql.Field{Type: gql.NewNonNull(gql.ID)},
		"bookingId":   &gql.Field{Type: gql.NewNonNull(gql.Int)},
		"companionId": &gql.Field{Type: gql.NewNonNull(gql.Int)},
		"clientId":    &gql.Field{Type: gql.NewNonNull(gql.Int)},
		"rating":      &gql.Field{Type: gql.NewNonNull(gql.Int)},
		"comment":     &gql.Field{Type: gql.String},
		"createdAt":   &gql.Field{Type: gql.NewNonNull(gql.String)},
	},
})

func NewSchema(companions *service.CompanionService, reviews *service.ReviewService) (gql.Schema, error) {
	query := gql.NewObject(gql.ObjectConfig{
		Name: "Query",
		Fields: gql.Fields{
			"companions": &gql.Field{
				Type: gql.NewNonNull(gql.NewList(gql.NewNonNull(companionType))),
				Args: gql.FieldConfigArgument{"service": &gql.ArgumentConfig{Type: gql.String}},
				Resolve: func(p gql.ResolveParams) (any, error) {
					service, _ := p.Args["service"].(string)
					list, err := companions.List(p.Context, service)
					if err != nil {
						return nil, publicError(err)
					}
					out := make([]companionDTO, 0, len(list))
					for _, c := range list {
						out = append(out, toCompanionDTO(c))
					}
					return out, nil
				},
			},
			"reviews": &gql.Field{
				Type: gql.NewNonNull(gql.NewList(gql.NewNonNull(reviewType))),
				Args: gql.FieldConfigArgument{
					"companionId": &gql.ArgumentConfig{Type: gql.NewNonNull(gql.Int)},
				},
				Resolve: func(p gql.ResolveParams) (any, error) {
					list, err := reviews.ListByCompanion(p.Context, p.Args["companionId"].(int))
					if err != nil {
						return nil, publicError(err)
					}
					out := make([]reviewDTO, 0, len(list))
					for _, r := range list {
						out = append(out, toReviewDTO(r))
					}
					return out, nil
				},
			},
		},
	})

	mutation := gql.NewObject(gql.ObjectConfig{
		Name: "Mutation",
		Fields: gql.Fields{
			"createReview": &gql.Field{
				Type: gql.NewNonNull(reviewType),
				Args: gql.FieldConfigArgument{
					"bookingId":   &gql.ArgumentConfig{Type: gql.NewNonNull(gql.Int)},
					"companionId": &gql.ArgumentConfig{Type: gql.NewNonNull(gql.Int)},
					"rating":      &gql.ArgumentConfig{Type: gql.NewNonNull(gql.Int)},
					"comment":     &gql.ArgumentConfig{Type: gql.String},
				},
				Resolve: func(p gql.ResolveParams) (any, error) {
					clientID, ok := middleware.UserIDFromContext(p.Context)
					if !ok {
						return nil, errors.New("unauthorized")
					}
					comment, _ := p.Args["comment"].(string)
					rev, err := reviews.Create(p.Context, clientID,
						p.Args["bookingId"].(int), p.Args["companionId"].(int), p.Args["rating"].(int), comment)
					if err != nil {
						return nil, publicError(err)
					}
					return toReviewDTO(*rev), nil
				},
			},
		},
	})

	return gql.NewSchema(gql.SchemaConfig{Query: query, Mutation: mutation})
}

func publicError(err error) error {
	switch {
	case errors.Is(err, domain.ErrInvalidInput), errors.Is(err, domain.ErrCompanionNotFound), errors.Is(err, domain.ErrNotFound):
		return err
	}
	log.Printf("internal error: %v", err)
	return errors.New("internal error")
}
