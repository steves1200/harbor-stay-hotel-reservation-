USE harborstay_hotel;

-- The counts should be 8 guests, 4 types, 8 rooms, 10 reservations,
-- 10 payments, 4 services and 9 reservation-service records.
SELECT 'guests' AS table_name, COUNT(*) AS records FROM guests
UNION ALL SELECT 'room_types',COUNT(*) FROM room_types
UNION ALL SELECT 'rooms',COUNT(*) FROM rooms
UNION ALL SELECT 'reservations',COUNT(*) FROM reservations
UNION ALL SELECT 'payments',COUNT(*) FROM payments
UNION ALL SELECT 'services',COUNT(*) FROM services
UNION ALL SELECT 'reservation_services',COUNT(*) FROM reservation_services;

-- Valid seed data should return zero overlapping non-cancelled stays.
SELECT a.reservation_id AS first_reservation,b.reservation_id AS second_reservation
FROM reservations a
JOIN reservations b ON a.room_id = b.room_id
  AND a.reservation_id < b.reservation_id
  AND a.check_in < b.check_out AND a.check_out > b.check_in
WHERE a.status <> 'CANCELLED' AND b.status <> 'CANCELLED';

-- Valid seed data should return zero over-capacity reservations.
SELECT r.reservation_id,r.guest_count,rt.max_guests
FROM reservations r
JOIN rooms rm ON rm.room_id = r.room_id
JOIN room_types rt ON rt.room_type_id = rm.room_type_id
WHERE r.guest_count > rt.max_guests;

-- Completed payments should total 2157.00 for the original dataset.
SELECT SUM(amount) AS total_completed_payments
FROM payments WHERE status = 'COMPLETED';

-- Q3 available rooms should be 101, 201, 202 and 401.
-- Run negative checks separately (uncomment one line at a time).
-- INSERT INTO room_types (type_name,max_guests,base_rate) VALUES ('Invalid',0,70);
-- INSERT INTO rooms (room_number,room_type_id,floor_number) VALUES ('999',999,9);
-- INSERT INTO guests (first_name,last_name,email,phone) VALUES ('Duplicate','Guest','amira@example.com','+00-555-0123');
