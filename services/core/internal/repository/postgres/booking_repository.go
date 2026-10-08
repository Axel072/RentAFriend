package postgres

import (
	"context"

	"github.com/jackc/pgx/v5/pgxpool"

	"rentafriend/core/internal/domain"
)

type BookingRepository struct{ pool *pgxpool.Pool }

func NewBookingRepository(pool *pgxpool.Pool) *BookingRepository {
	return &BookingRepository{pool: pool}
}

func (r *BookingRepository) Create(ctx context.Context, b *domain.Booking) error {
	return r.pool.QueryRow(ctx,
		`INSERT INTO bookings (client_id, companion_id, service_type, booking_date, hours)
		 VALUES ($1, $2, $3, $4, $5) RETURNING id, status, created_at`,
		b.ClientID, b.CompanionID, b.ServiceType, b.BookingDate, b.Hours).
		Scan(&b.ID, &b.Status, &b.CreatedAt)
}

func (r *BookingRepository) ListByClient(ctx context.Context, clientID int) ([]domain.Booking, error) {
	rows, err := r.pool.Query(ctx,
		`SELECT id, client_id, companion_id, service_type, booking_date, hours, status, created_at
		 FROM bookings WHERE client_id = $1 ORDER BY booking_date DESC, id DESC`, clientID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	bookings := []domain.Booking{}
	for rows.Next() {
		var b domain.Booking
		if err := rows.Scan(&b.ID, &b.ClientID, &b.CompanionID, &b.ServiceType,
			&b.BookingDate, &b.Hours, &b.Status, &b.CreatedAt); err != nil {
			return nil, err
		}
		bookings = append(bookings, b)
	}
	return bookings, rows.Err()
}
