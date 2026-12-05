-- =====================================================================
-- Part 5: SQL data verification
-- Engine : PostgreSQL 18
-- Fiddle : https://www.db-fiddle.com/f/3JtGxMBZNmWGV3Gd5waM91/0
-- Output : evidence/SQL-output.txt (every query with its result)
-- "Now"  : 2026-03-01 00:00
-- Convention used throughout: a stay occupies nights [checkin, checkout)
--   i.e. the checkout day is free again (guest leaves that morning).
-- Status is compared case-insensitively where noted, because the data
--   contains both 'confirmed' and 'Confirmed' (see audit A5).
-- =====================================================================


-- ---------------------------------------------------------------------
-- SECTION 0: Schema + data (copied from the assessment, run first)
-- ---------------------------------------------------------------------
CREATE TABLE rooms (id INT PRIMARY KEY, room_number TEXT, room_type TEXT, beds INT, price_per_night INT, accessible BOOLEAN);
CREATE TABLE guests (id INT PRIMARY KEY, firstname TEXT, lastname TEXT, email TEXT, phone TEXT, created_at DATE);
CREATE TABLE bookings (id INT PRIMARY KEY, room_id INT, guest_id INT, checkin DATE, checkout DATE, totalprice INT, depositpaid BOOLEAN, status TEXT, created_at TIMESTAMP);
CREATE TABLE payments (id INT PRIMARY KEY, booking_id INT, amount INT, kind TEXT, status TEXT, paid_at TIMESTAMP);
CREATE TABLE messages (id INT PRIMARY KEY, guest_id INT, subject TEXT, created_at TIMESTAMP, is_read BOOLEAN);

INSERT INTO rooms VALUES
(1,'101','Single',1,2500,FALSE),
(2,'102','Double',2,4000,TRUE),
(3,'103','Twin',2,3800,FALSE),
(4,'201','Family',4,6500,TRUE),
(5,'202','Suite',2,NULL,FALSE),
(6,'101','Double',2,4000,FALSE),
(7,'203','Single',1,0,FALSE);

INSERT INTO guests VALUES
(1,'Rahul','Verma','rahul.verma@example.com','9800000001','2026-01-04'),
(2,'Meera','Nair','meera.nair@example.com','9800000002','2026-01-09'),
(3,'Arjun','Mehta','arjun.mehta@example.com',NULL,'2026-01-15'),
(4,'Rahul','Verma','Rahul.Verma@example.com','9800000001','2026-01-20'),
(5,'Fatima','Khan','fatima.khanexample.com','9800000005','2026-02-01'),
(6,'Daniel','Joseph','daniel.joseph@example.com','9800000006','2026-02-11'),
(7,'Priya','Iyer','priya.iyer@example.com','9800000007','2026-02-14'),
(8,'Sameer','Ali','sameer.ali@example.com','9800000008','2026-02-25');

INSERT INTO bookings VALUES
(1,1,1,'2026-03-10','2026-03-14',10000,TRUE,'confirmed','2026-02-01 10:00'),
(2,1,2,'2026-03-12','2026-03-15',7500,TRUE,'confirmed','2026-02-03 11:30'),
(3,2,3,'2026-03-05','2026-03-03',8000,FALSE,'confirmed','2026-02-04 09:15'),
(4,3,4,'2026-03-20','2026-03-20',3800,FALSE,'confirmed','2026-02-06 16:00'),
(5,4,6,'2026-02-10','2026-02-13',19500,TRUE,'confirmed','2026-02-20 12:00'),
(6,9,7,'2026-03-08','2026-03-09',2500,TRUE,'confirmed','2026-02-15 08:45'),
(7,2,42,'2026-03-18','2026-03-21',12000,TRUE,'confirmed','2026-02-16 14:20'),
(8,4,2,'2026-03-25','2026-03-28',21000,TRUE,'Confirmed','2026-02-18 19:05'),
(9,3,8,'2026-03-12','2026-03-14',7600,TRUE,'cancelled','2026-02-22 07:40'),
(10,2,1,'2026-04-02','2026-04-04',8000,FALSE,'confirmed','2026-02-26 21:10'),
(11,6,6,'2026-03-12','2026-03-13',4000,TRUE,'confirmed','2026-02-27 10:00');

INSERT INTO payments VALUES
(1,1,10000,'charge','captured','2026-02-01 10:02'),
(2,2,7500,'charge','captured','2026-02-03 11:31'),
(3,2,7500,'charge','captured','2026-02-03 11:31'),
(4,5,19500,'charge','captured','2026-02-20 12:01'),
(5,8,25000,'charge','captured','2026-02-18 19:06'),
(6,9,7600,'charge','captured','2026-02-22 07:41'),
(7,15,4000,'charge','captured','2026-02-24 13:00'),
(8,11,4000,'charge','failed','2026-02-27 10:01'),
(9,6,2500,'charge','captured','2026-02-15 08:40');

INSERT INTO messages VALUES
(1,2,'Late check-in','2026-02-03 12:00',TRUE),
(2,1,'Parking','2026-02-02 09:00',FALSE),
(3,99,'Refund request','2026-02-23 18:30',FALSE),
(4,8,'Cancellation','2026-02-22 07:45',TRUE);


-- =====================================================================
-- SECTION 1: Required queries
-- =====================================================================

-- Q1. Every room with its number of confirmed bookings and total booked value (0 when none); LEFT JOIN keeps rooms with no bookings, status compared case-insensitively.
SELECT r.id, r.room_number, r.room_type,
       COUNT(b.id)                    AS confirmed_bookings,
       COALESCE(SUM(b.totalprice), 0) AS total_booked_value
FROM rooms r
LEFT JOIN bookings b
       ON b.room_id = r.id
      AND LOWER(TRIM(b.status)) = 'confirmed'
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;

-- Q1b. Same as Q1 but with a strict, case-sensitive match, to show how the 'Confirmed' row (booking 8) silently drops out of revenue.
SELECT r.id, r.room_number,
       COUNT(b.id) AS confirmed_bookings_strict,
       COALESCE(SUM(b.totalprice), 0) AS total_value_strict
FROM rooms r
LEFT JOIN bookings b ON b.room_id = r.id AND b.status = 'confirmed'
GROUP BY r.id, r.room_number
ORDER BY r.id;

-- Q2. Guests with more than one booking (any status), grouped by guest id, using GROUP BY and HAVING.
SELECT g.id, g.firstname, g.lastname, g.email, COUNT(b.id) AS booking_count
FROM guests g
JOIN bookings b ON b.guest_id = g.id
GROUP BY g.id, g.firstname, g.lastname, g.email
HAVING COUNT(b.id) > 1
ORDER BY booking_count DESC, g.id;

-- Q2b. Same question by person (lower-cased email) instead of guest id, which reveals duplicate guest records (Rahul Verma = ids 1 and 4).
SELECT LOWER(g.email) AS person_email,
       STRING_AGG(DISTINCT g.id::TEXT, ',') AS guest_ids,
       COUNT(b.id) AS booking_count
FROM guests g
JOIN bookings b ON b.guest_id = g.id
GROUP BY LOWER(g.email)
HAVING COUNT(b.id) > 1
ORDER BY booking_count DESC;

-- Q3. Rooms free for the nights of 12 and 13 March (check in 2026-03-12, check out morning of 2026-03-14): no non-cancelled booking overlaps [12th, 14th).
SELECT r.id, r.room_number, r.room_type, r.price_per_night
FROM rooms r
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings b
    WHERE b.room_id = r.id
      AND LOWER(TRIM(b.status)) <> 'cancelled'
      AND b.checkin  < DATE '2026-03-14'   -- starts before we leave
      AND b.checkout > DATE '2026-03-12'   -- ends after we arrive
)
ORDER BY r.id;

-- Q4. Nights booked per room in March 2026: each non-cancelled stay is clipped to [1 Mar, 1 Apr), invalid (negative) ranges count as 0, every room listed. Note room 1 shows 7 because bookings 1 and 2 overlap (double booking, see A6).
SELECT r.id, r.room_number,
       COALESCE(SUM(
           CASE WHEN b.id IS NULL THEN 0   -- LEAST/GREATEST ignore NULLs in PostgreSQL, so guard rooms with no bookings
                ELSE GREATEST(0,
                       LEAST(b.checkout, DATE '2026-04-01')
                     - GREATEST(b.checkin, DATE '2026-03-01'))
           END
       ), 0) AS nights_booked_march_2026
FROM rooms r
LEFT JOIN bookings b
       ON b.room_id = r.id
      AND LOWER(TRIM(b.status)) <> 'cancelled'
GROUP BY r.id, r.room_number
ORDER BY r.id;


-- =====================================================================
-- SECTION 2: Data audit
-- For each check: query, then (in report) its output, the likely
-- application bug, and the constraint that would have prevented it.
-- =====================================================================

-- A1. Bookings whose checkout is before checkin (impossible stay).
SELECT id, room_id, guest_id, checkin, checkout FROM bookings WHERE checkout < checkin;
-- Likely bug: no server-side date validation (or fields swapped).  Prevention: CHECK (checkout > checkin)

-- A2. Zero-night bookings (checkout = checkin) that still carry a price.
SELECT id, room_id, checkin, checkout, totalprice FROM bookings WHERE checkout = checkin;
-- Likely bug: validation uses >= instead of >.  Prevention: CHECK (checkout > checkin)

-- A3. Bookings pointing at a room that does not exist (orphan room_id).
SELECT b.id, b.room_id FROM bookings b LEFT JOIN rooms r ON r.id = b.room_id WHERE r.id IS NULL;
-- Likely bug: room deleted without cascading / client-supplied id not checked.  Prevention: FOREIGN KEY (room_id) REFERENCES rooms(id)

-- A4. Bookings pointing at a guest that does not exist (orphan guest_id).
SELECT b.id, b.guest_id FROM bookings b LEFT JOIN guests g ON g.id = b.guest_id WHERE g.id IS NULL;
-- Likely bug: guest delete/merge left bookings behind.  Prevention: FOREIGN KEY (guest_id) REFERENCES guests(id)

-- A5. Status values that are not in the expected set / differ only by case.
SELECT status, COUNT(*) FROM bookings GROUP BY status ORDER BY status;
SELECT id, status FROM bookings WHERE status NOT IN ('confirmed','cancelled');
-- Likely bug: free-text status from a different client/admin screen.  Prevention: CHECK (status IN ('confirmed','cancelled')) or an ENUM type

-- A6. Overlapping (double) bookings of the same room, ignoring cancelled ones.
SELECT a.id AS booking_a, b.id AS booking_b, a.room_id,
       a.checkin AS a_in, a.checkout AS a_out, b.checkin AS b_in, b.checkout AS b_out
FROM bookings a
JOIN bookings b
  ON a.room_id = b.room_id AND a.id < b.id
 AND a.checkin < b.checkout AND b.checkin < a.checkout
WHERE LOWER(a.status) <> 'cancelled' AND LOWER(b.status) <> 'cancelled';
-- Likely bug: availability check missing or race condition between two requests.  Prevention: EXCLUDE USING gist (room_id WITH =, daterange(checkin, checkout) WITH &&) WHERE (status <> 'cancelled')

-- A7. Duplicate room numbers (two rooms both labelled '101').
SELECT room_number, COUNT(*), STRING_AGG(id::TEXT, ',') AS room_ids FROM rooms GROUP BY room_number HAVING COUNT(*) > 1;
-- Likely bug: admin "create room" does not check uniqueness.  Prevention: UNIQUE (room_number)

-- A8. Rooms with a missing or zero price.
SELECT id, room_number, room_type, price_per_night FROM rooms WHERE price_per_night IS NULL OR price_per_night <= 0;
-- Likely bug: price field optional/defaulted to 0 in admin form.  Prevention: price_per_night INT NOT NULL CHECK (price_per_night > 0)

-- A9. Duplicate guests: same email ignoring case (and same phone).
SELECT LOWER(email) AS email_ci, COUNT(*), STRING_AGG(id::TEXT, ',') AS guest_ids FROM guests GROUP BY LOWER(email) HAVING COUNT(*) > 1;
SELECT phone, COUNT(*), STRING_AGG(id::TEXT, ',') AS guest_ids FROM guests WHERE phone IS NOT NULL GROUP BY phone HAVING COUNT(*) > 1;
-- Likely bug: email compared case-sensitively at sign-up.  Prevention: UNIQUE INDEX ON guests (LOWER(email))

-- A10. Invalid email format and missing contact details.
SELECT id, email FROM guests WHERE email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$';
SELECT id, firstname, lastname FROM guests WHERE phone IS NULL OR email IS NULL;
-- Likely bug: no format validation on the server.  Prevention: CHECK (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'), NOT NULL on required contact fields

-- A11. Booking total price does not equal nights x room price.
SELECT b.id, b.room_id, (b.checkout - b.checkin) AS nights, r.price_per_night,
       (b.checkout - b.checkin) * r.price_per_night AS expected_total, b.totalprice
FROM bookings b JOIN rooms r ON r.id = b.room_id
WHERE b.totalprice IS DISTINCT FROM (b.checkout - b.checkin) * r.price_per_night;
-- Likely bug: price trusted from client, or room price changed after booking.  Prevention: compute total server-side; store price_per_night on the booking; CHECK (totalprice > 0)

-- A12. Duplicate payments: same booking charged more than once successfully.
SELECT booking_id, COUNT(*) AS captured_charges, SUM(amount) AS total_captured
FROM payments WHERE kind = 'charge' AND status = 'captured'
GROUP BY booking_id HAVING COUNT(*) > 1;
-- Likely bug: double-click / retry without idempotency key.  Prevention: idempotency key + UNIQUE (booking_id) WHERE kind='charge' AND status='captured' (partial unique index)

-- A13. Captured amount does not match the booking total.
SELECT b.id AS booking_id, b.totalprice, SUM(p.amount) AS captured
FROM bookings b JOIN payments p ON p.booking_id = b.id AND p.status = 'captured'
GROUP BY b.id, b.totalprice
HAVING SUM(p.amount) <> b.totalprice;
-- Likely bug: amount taken from a stale quote / client.  Prevention: payment service reads amount from booking; reconciliation job

-- A14. Payments for bookings that do not exist (orphan booking_id).
SELECT p.* FROM payments p LEFT JOIN bookings b ON b.id = p.booking_id WHERE b.id IS NULL;
-- Likely bug: booking rolled back/deleted after payment.  Prevention: FOREIGN KEY (booking_id) REFERENCES bookings(id)

-- A15. Cancelled bookings that still hold a captured payment with no refund.
SELECT b.id, b.status, p.amount, p.status AS payment_status
FROM bookings b JOIN payments p ON p.booking_id = b.id
WHERE LOWER(b.status) = 'cancelled' AND p.status = 'captured'
  AND NOT EXISTS (SELECT 1 FROM payments r WHERE r.booking_id = b.id AND r.kind = 'refund');
-- Likely bug: cancellation flow does not trigger a refund.  Prevention: cancellation + refund in one transaction; reconciliation report

-- A16. Confirmed bookings with no successful payment although depositpaid = TRUE.
SELECT b.id, b.status, b.depositpaid
FROM bookings b
WHERE LOWER(b.status) = 'confirmed' AND b.depositpaid
  AND NOT EXISTS (SELECT 1 FROM payments p WHERE p.booking_id = b.id AND p.status = 'captured');
-- Likely bug: depositpaid set from request before payment result is known.  Prevention: derive depositpaid from payments, not stored separately

-- A17. Payment recorded before its booking existed.
SELECT p.id AS payment_id, p.booking_id, p.paid_at, b.created_at AS booking_created
FROM payments p JOIN bookings b ON b.id = p.booking_id
WHERE p.paid_at < b.created_at;
-- Likely bug: clock/timezone mismatch between services or created_at overwritten on update.  Prevention: CHECK via trigger; use DB server time (DEFAULT now())

-- A18. Booking created after the stay had already ended (back-dated booking).
SELECT id, checkin, checkout, created_at FROM bookings WHERE created_at::DATE > checkout;
-- Likely bug: no "checkin must be in the future" rule.  Prevention: application rule checkin >= booking date (CHECK via trigger)

-- A19. Messages from guests that do not exist.
SELECT m.* FROM messages m LEFT JOIN guests g ON g.id = m.guest_id WHERE g.id IS NULL;
-- Likely bug: guest deleted, messages orphaned.  Prevention: FOREIGN KEY (guest_id) REFERENCES guests(id)

-- A20. Regression check: bookings made on a room that has no valid price (returns no rows today, kept so it fails loudly if it ever happens).
SELECT b.id, b.room_id, r.price_per_night FROM bookings b JOIN rooms r ON r.id = b.room_id WHERE r.price_per_night IS NULL OR r.price_per_night = 0;


-- =====================================================================
-- SECTION 3: Constraints that would have prevented the problems above
-- (Run on an EMPTY copy of the schema; on the current data they fail,
--  which itself proves the data violates them.)
-- =====================================================================
-- ALTER TABLE rooms    ADD CONSTRAINT uq_room_number UNIQUE (room_number);
-- ALTER TABLE rooms    ADD CONSTRAINT ck_price CHECK (price_per_night > 0), ALTER COLUMN price_per_night SET NOT NULL;
-- ALTER TABLE bookings ADD CONSTRAINT fk_room  FOREIGN KEY (room_id)  REFERENCES rooms(id);
-- ALTER TABLE bookings ADD CONSTRAINT fk_guest FOREIGN KEY (guest_id) REFERENCES guests(id);
-- ALTER TABLE bookings ADD CONSTRAINT ck_dates CHECK (checkout > checkin);
-- ALTER TABLE bookings ADD CONSTRAINT ck_status CHECK (status IN ('confirmed','cancelled'));
-- CREATE EXTENSION IF NOT EXISTS btree_gist;
-- ALTER TABLE bookings ADD CONSTRAINT no_overlap EXCLUDE USING gist (room_id WITH =, daterange(checkin, checkout) WITH &&) WHERE (status <> 'cancelled');
-- ALTER TABLE payments ADD CONSTRAINT fk_booking FOREIGN KEY (booking_id) REFERENCES bookings(id);
-- CREATE UNIQUE INDEX uq_one_capture ON payments (booking_id) WHERE kind = 'charge' AND status = 'captured';
-- CREATE UNIQUE INDEX uq_guest_email ON guests (LOWER(email));
-- ALTER TABLE guests   ADD CONSTRAINT ck_email CHECK (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$');
-- ALTER TABLE messages ADD CONSTRAINT fk_msg_guest FOREIGN KEY (guest_id) REFERENCES guests(id);


-- =====================================================================
-- SECTION 4: From data to API (Restful-booker) - fill in after testing
-- Problem 1: checkout before checkin (A1)  -> POST /booking with
--            "checkin":"2026-03-05","checkout":"2026-03-03"
--            Result: <status code + response body>  evidence/SQL-API-01.png
-- Problem 2: zero / negative price (A8/A11) -> POST /booking with
--            "totalprice": 0  (or -100)
--            Result: <status code + response body>  evidence/SQL-API-02.png
-- =====================================================================
