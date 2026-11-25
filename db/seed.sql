-- db/seed.sql — schema and starter rows for the Bookings Platform.
-- Idempotent: safe to run more than once (Lab 3, Lab 12 init Job, chart hook).
CREATE TABLE IF NOT EXISTS bookings (
    id          SERIAL PRIMARY KEY,
    guest_name  TEXT        NOT NULL,
    room        TEXT        NOT NULL,
    nights      INTEGER     NOT NULL DEFAULT 1,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO bookings (guest_name, room, nights)
SELECT 'Ada Lovelace', '101', 2
WHERE NOT EXISTS (SELECT 1 FROM bookings WHERE guest_name = 'Ada Lovelace');

INSERT INTO bookings (guest_name, room, nights)
SELECT 'Grace Hopper', '204', 3
WHERE NOT EXISTS (SELECT 1 FROM bookings WHERE guest_name = 'Grace Hopper');

INSERT INTO bookings (guest_name, room, nights)
SELECT 'Alan Turing', '305', 1
WHERE NOT EXISTS (SELECT 1 FROM bookings WHERE guest_name = 'Alan Turing');
