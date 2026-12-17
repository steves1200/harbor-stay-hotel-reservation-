USE harborstay_hotel;

-- Q1: Create, read, update and delete a demonstration guest safely.
START TRANSACTION;
INSERT INTO guests (first_name,last_name,email,phone)
VALUES ('Demo','Guest','demo.crud@example.com','+00-555-0199');
SET @demo_guest_id = LAST_INSERT_ID();
SELECT * FROM guests WHERE guest_id = @demo_guest_id;
UPDATE guests SET phone = '+00-555-0200' WHERE guest_id = @demo_guest_id;
SELECT * FROM guests WHERE guest_id = @demo_guest_id;
DELETE FROM guests WHERE guest_id = @demo_guest_id;
SELECT COUNT(*) AS remaining_demo_guests FROM guests WHERE guest_id = @demo_guest_id;
ROLLBACK;

-- Q2: Guest and room details for each reservation (multi-table JOIN).
SELECT r.reservation_id, CONCAT(g.first_name,' ',g.last_name) AS guest_name,
       rm.room_number, rt.type_name, r.check_in, r.check_out, r.status
FROM reservations r
JOIN guests g ON g.guest_id = r.guest_id
JOIN rooms rm ON rm.room_id = r.room_id
JOIN room_types rt ON rt.room_type_id = rm.room_type_id
ORDER BY r.check_in, r.reservation_id;

-- Q3: Available rooms for an arrival and departure with minimum capacity.
SET @arrival = '2026-12-18';
SET @departure = '2026-12-20';
SET @party_size = 2;
SELECT rm.room_number, rt.type_name, rt.max_guests, rt.base_rate
FROM rooms rm
JOIN room_types rt ON rt.room_type_id = rm.room_type_id
WHERE rm.operational_status = 'IN_SERVICE'
  AND rt.max_guests >= @party_size
  AND NOT EXISTS (
    SELECT 1 FROM reservations r
    WHERE r.room_id = rm.room_id
      AND r.status IN ('CONFIRMED','CHECKED_IN','CHECKED_OUT')
      AND r.check_in < @departure
      AND r.check_out > @arrival
  )
ORDER BY rt.base_rate, rm.room_number;

-- Q4: Reservation totals, payments and outstanding balances.
SELECT reservation_id, guest_name, room_number, nights, room_total, service_total,
       total_charge, paid_total, balance
FROM v_reservation_summary
ORDER BY reservation_id;

-- Q5: Outstanding active accounts (pending and failed payments are excluded).
SELECT reservation_id, guest_name, total_charge, paid_total, balance
FROM v_reservation_summary
WHERE status IN ('CONFIRMED','CHECKED_IN') AND balance > 0
ORDER BY balance DESC;

-- Q6: Actual payments received by month and payment method.
SELECT DATE_FORMAT(payment_date,'%Y-%m') AS payment_month,
       method, COUNT(*) AS payment_count, SUM(amount) AS received_total
FROM payments
WHERE status = 'COMPLETED'
GROUP BY DATE_FORMAT(payment_date,'%Y-%m'), method
ORDER BY payment_month, method;

-- Q7: Number of reservations and booked room nights by room type.
SELECT rt.type_name,
       COUNT(r.reservation_id) AS non_cancelled_reservations,
       COALESCE(SUM(DATEDIFF(r.check_out,r.check_in)),0) AS booked_nights
FROM room_types rt
LEFT JOIN rooms rm ON rm.room_type_id = rt.room_type_id
LEFT JOIN reservations r ON r.room_id = rm.room_id AND r.status <> 'CANCELLED'
GROUP BY rt.room_type_id, rt.type_name
ORDER BY booked_nights DESC, rt.type_name;

-- Q8: Most frequently purchased services (many-to-many relationship).
SELECT s.service_name, COALESCE(SUM(CASE WHEN r.status <> 'CANCELLED' THEN rs.quantity ELSE 0 END),0) AS units_sold,
       COALESCE(SUM(CASE WHEN r.status <> 'CANCELLED' THEN rs.quantity * rs.unit_price ELSE 0 END),0) AS service_revenue
FROM services s
LEFT JOIN reservation_services rs ON rs.service_id = s.service_id
LEFT JOIN reservations r ON r.reservation_id = rs.reservation_id
GROUP BY s.service_id, s.service_name
ORDER BY units_sold DESC, s.service_name;

-- Q9: Repeat guests using GROUP BY, HAVING, and a non-cancelled filter.
SELECT g.guest_id, CONCAT(g.first_name,' ',g.last_name) AS guest_name,
       COUNT(r.reservation_id) AS reservations
FROM guests g
JOIN reservations r ON r.guest_id = g.guest_id
WHERE r.status <> 'CANCELLED'
GROUP BY g.guest_id,g.first_name,g.last_name
HAVING COUNT(r.reservation_id) >= 2
ORDER BY reservations DESC, guest_name;

-- Q10: Upcoming arrivals in a fixed demonstration date range.
SELECT r.reservation_id, CONCAT(g.first_name,' ',g.last_name) AS guest_name,
       rm.room_number, r.check_in, r.check_out
FROM reservations r
JOIN guests g ON g.guest_id = r.guest_id
JOIN rooms rm ON rm.room_id = r.room_id
WHERE r.status = 'CONFIRMED'
  AND r.check_in >= '2026-12-17' AND r.check_in < '2026-12-26'
ORDER BY r.check_in, r.reservation_id;

-- Q11: Show optimizer plan and schema indexes for a room/date lookup.
EXPLAIN SELECT reservation_id, status
FROM reservations
WHERE room_id = 3 AND check_in < '2026-12-25'
  AND check_out > '2026-12-22'
  AND status IN ('CONFIRMED','CHECKED_IN','CHECKED_OUT');
SHOW INDEX FROM reservations;
