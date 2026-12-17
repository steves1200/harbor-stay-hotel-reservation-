USE harborstay_hotel;

-- A guest can reserve room 102 immediately after an earlier guest checks out.
CALL sp_create_reservation(1, 2, '2026-12-20', '2026-12-22', 2, @new_booking);
SELECT * FROM v_reservation_summary WHERE reservation_id = @new_booking;
-- Remove this demonstration-only reservation to preserve the seed dataset.
DELETE FROM reservations WHERE reservation_id = @new_booking;

-- Run each negative test separately in Workbench.
-- Uncomment only one CALL at a time. The expected outcome is an error.

-- Existing reservation overlaps the requested stay:
-- CALL sp_create_reservation(1, 2, '2026-12-19', '2026-12-21', 1, @new_booking);

-- Room is under maintenance:
-- CALL sp_create_reservation(1, 6, '2026-12-20', '2026-12-22', 2, @new_booking);

-- Guest count exceeds capacity:
-- CALL sp_create_reservation(1, 2, '2026-12-20', '2026-12-22', 4, @new_booking);

-- Checkout is not after check-in:
-- CALL sp_create_reservation(1, 2, '2026-12-22', '2026-12-20', 1, @new_booking);
