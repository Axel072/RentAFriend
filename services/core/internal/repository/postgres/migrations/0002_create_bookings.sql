-- +goose Up
CREATE TABLE bookings (
    id            SERIAL PRIMARY KEY,
    client_id     INT NOT NULL REFERENCES users(id),
    companion_id  INT NOT NULL REFERENCES users(id),
    service_type  TEXT NOT NULL,
    booking_date  TIMESTAMPTZ NOT NULL,
    hours         INT NOT NULL CHECK (hours > 0),
    status        TEXT NOT NULL DEFAULT 'pending'
                  CHECK (status IN ('pending', 'confirmed', 'completed', 'cancelled')),
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- +goose Down
DROP TABLE bookings;
