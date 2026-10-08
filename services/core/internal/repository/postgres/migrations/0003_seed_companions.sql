-- +goose Up
INSERT INTO users (email, password_hash, full_name, role) VALUES
  ('mika@example.com', 'seed', 'Mika Tanaka', 'companion'),
  ('daniel@example.com', 'seed', 'Daniel Rojas', 'companion'),
  ('sofia@example.com', 'seed', 'Sofia Herrera', 'companion');

-- +goose Down
DELETE FROM users WHERE email IN ('mika@example.com', 'daniel@example.com', 'sofia@example.com');
