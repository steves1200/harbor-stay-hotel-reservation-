CREATE DATABASE IF NOT EXISTS harborstay_hotel
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE harborstay_hotel;

CREATE TABLE guests (
    guest_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(30) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE room_types (
    room_type_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    max_guests TINYINT UNSIGNED NOT NULL,
    base_rate DECIMAL(10,2) NOT NULL,
    CONSTRAINT chk_type_capacity CHECK (max_guests > 0),
    CONSTRAINT chk_type_rate CHECK (base_rate > 0)
) ENGINE=InnoDB;

CREATE TABLE rooms (
    room_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    room_number VARCHAR(10) NOT NULL UNIQUE,
    room_type_id INT UNSIGNED NOT NULL,
    floor_number TINYINT UNSIGNED NOT NULL,
    operational_status ENUM('IN_SERVICE','MAINTENANCE') NOT NULL DEFAULT 'IN_SERVICE',
    CONSTRAINT fk_room_type FOREIGN KEY (room_type_id)
        REFERENCES room_types(room_type_id),
    INDEX idx_room_type_status (room_type_id, operational_status)
) ENGINE=InnoDB;

CREATE TABLE reservations (
    reservation_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    guest_id INT UNSIGNED NOT NULL,
    room_id INT UNSIGNED NOT NULL,
    check_in DATE NOT NULL,
    check_out DATE NOT NULL,
    guest_count TINYINT UNSIGNED NOT NULL,
    nightly_rate DECIMAL(10,2) NOT NULL,
    status ENUM('CONFIRMED','CHECKED_IN','CHECKED_OUT','CANCELLED') NOT NULL DEFAULT 'CONFIRMED',
    booked_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_res_guest FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
    CONSTRAINT fk_res_room FOREIGN KEY (room_id) REFERENCES rooms(room_id),
    CONSTRAINT chk_res_dates CHECK (check_out > check_in),
    CONSTRAINT chk_res_guests CHECK (guest_count > 0),
    CONSTRAINT chk_res_rate CHECK (nightly_rate > 0),
    INDEX idx_res_room_dates (room_id, check_in, check_out, status),
    INDEX idx_res_guest (guest_id),
    INDEX idx_res_checkin_status (check_in, status)
) ENGINE=InnoDB;

CREATE TABLE payments (
    payment_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    reservation_id INT UNSIGNED NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    method ENUM('CARD','CASH','BANK_TRANSFER') NOT NULL,
    status ENUM('COMPLETED','PENDING','FAILED') NOT NULL,
    payment_date DATETIME NOT NULL,
    CONSTRAINT fk_payment_res FOREIGN KEY (reservation_id)
        REFERENCES reservations(reservation_id),
    CONSTRAINT chk_payment_amount CHECK (amount > 0),
    INDEX idx_payment_res_status (reservation_id, status)
) ENGINE=InnoDB;

CREATE TABLE services (
    service_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    service_name VARCHAR(80) NOT NULL UNIQUE,
    current_price DECIMAL(10,2) NOT NULL,
    CONSTRAINT chk_service_price CHECK (current_price > 0)
) ENGINE=InnoDB;

CREATE TABLE reservation_services (
    reservation_id INT UNSIGNED NOT NULL,
    service_id INT UNSIGNED NOT NULL,
    quantity SMALLINT UNSIGNED NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (reservation_id, service_id),
    CONSTRAINT fk_rs_res FOREIGN KEY (reservation_id)
        REFERENCES reservations(reservation_id),
    CONSTRAINT fk_rs_service FOREIGN KEY (service_id)
        REFERENCES services(service_id),
    CONSTRAINT chk_rs_quantity CHECK (quantity > 0),
    CONSTRAINT chk_rs_price CHECK (unit_price > 0),
    INDEX idx_rs_service (service_id)
) ENGINE=InnoDB;

CREATE VIEW v_reservation_summary AS
SELECT r.reservation_id,
       CONCAT(g.first_name, ' ', g.last_name) AS guest_name,
       rm.room_number,
       rt.type_name,
       r.check_in, r.check_out,
       DATEDIFF(r.check_out, r.check_in) AS nights,
       r.guest_count,
       r.status,
       r.nightly_rate,
       DATEDIFF(r.check_out, r.check_in) * r.nightly_rate AS room_total,
       COALESCE(s.service_total, 0) AS service_total,
       DATEDIFF(r.check_out, r.check_in) * r.nightly_rate +
           COALESCE(s.service_total, 0) AS total_charge,
       COALESCE(p.paid_total, 0) AS paid_total,
       DATEDIFF(r.check_out, r.check_in) * r.nightly_rate +
           COALESCE(s.service_total, 0) - COALESCE(p.paid_total, 0) AS balance
FROM reservations r
JOIN guests g ON g.guest_id = r.guest_id
JOIN rooms rm ON rm.room_id = r.room_id
JOIN room_types rt ON rt.room_type_id = rm.room_type_id
LEFT JOIN (
    SELECT reservation_id, SUM(quantity * unit_price) AS service_total
    FROM reservation_services
    GROUP BY reservation_id
) s ON s.reservation_id = r.reservation_id
LEFT JOIN (
    SELECT reservation_id, SUM(amount) AS paid_total
    FROM payments
    WHERE status = 'COMPLETED'
    GROUP BY reservation_id
) p ON p.reservation_id = r.reservation_id
WHERE r.status <> 'CANCELLED';

DELIMITER //
CREATE PROCEDURE sp_create_reservation(
    IN p_guest_id INT UNSIGNED,
    IN p_room_id INT UNSIGNED,
    IN p_check_in DATE,
    IN p_check_out DATE,
    IN p_guest_count INT UNSIGNED,
    OUT p_reservation_id INT UNSIGNED
)
BEGIN
    DECLARE v_room_type_id INT UNSIGNED DEFAULT NULL;
    DECLARE v_room_status VARCHAR(20);
    DECLARE v_capacity INT UNSIGNED;
    DECLARE v_rate DECIMAL(10,2);
    DECLARE v_conflicts INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_reservation_id = NULL;
    IF p_check_in IS NULL OR p_check_out IS NULL OR p_check_out <= p_check_in
       OR p_guest_count IS NULL OR p_guest_count = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid stay dates or guest count';
    END IF;

    START TRANSACTION;
    SELECT room_type_id, operational_status
      INTO v_room_type_id, v_room_status
      FROM rooms WHERE room_id = p_room_id FOR UPDATE;

    IF v_room_type_id IS NULL OR v_room_status <> 'IN_SERVICE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Room is unavailable or does not exist';
    END IF;

    SELECT max_guests, base_rate INTO v_capacity, v_rate
    FROM room_types WHERE room_type_id = v_room_type_id;

    IF p_guest_count > v_capacity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Guest count exceeds room capacity';
    END IF;

    SELECT COUNT(*) INTO v_conflicts
    FROM reservations
    WHERE room_id = p_room_id
      AND status IN ('CONFIRMED','CHECKED_IN','CHECKED_OUT')
      AND check_in < p_check_out
      AND check_out > p_check_in;

    IF v_conflicts > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Room is already reserved for these dates';
    END IF;

    INSERT INTO reservations
      (guest_id, room_id, check_in, check_out, guest_count, nightly_rate)
    VALUES
      (p_guest_id, p_room_id, p_check_in, p_check_out, p_guest_count, v_rate);

    SET p_reservation_id = LAST_INSERT_ID();
    COMMIT;
END//
DELIMITER ;
