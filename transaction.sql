SELECT * FROM copies WHERE copy_id IN (1, 2);
SELECT * FROM bookings ORDER BY booking_id DESC LIMIT 3;
SELECT * FROM booking_items ORDER BY item_id DESC LIMIT 3;

BEGIN;

INSERT INTO bookings (client_id, employee_id, created_at, due_date)
VALUES (1, 1, DATE '2024-12-10', DATE '2024-12-25')
RETURNING booking_id;

INSERT INTO booking_items (booking_id, copy_id, returned_at)
VALUES (currval('bookings_booking_id_seq'), 1, NULL),
       (currval('bookings_booking_id_seq'), 2, NULL);

UPDATE copies
SET status = 'booked'
WHERE copy_id IN (1, 2);

COMMIT;

SELECT * FROM copies WHERE copy_id IN (1, 2);
SELECT * FROM bookings ORDER BY booking_id DESC LIMIT 1;
SELECT * FROM booking_items ORDER BY item_id DESC LIMIT 2;

SELECT * FROM copies WHERE copy_id IN (3, 4);
SELECT * FROM bookings ORDER BY booking_id DESC LIMIT 3;

BEGIN;

INSERT INTO bookings (client_id, employee_id, created_at, due_date)
VALUES (2, 2, DATE '2024-12-11', DATE '2024-12-26')
RETURNING booking_id;

INSERT INTO booking_items (booking_id, copy_id, returned_at)
VALUES (currval('bookings_booking_id_seq'), 9999, NULL);

ROLLBACK;

SELECT * FROM bookings WHERE booking_id > 34;
SELECT * FROM booking_items WHERE booking_id > 34;
SELECT * FROM copies WHERE copy_id IN (3, 4);
