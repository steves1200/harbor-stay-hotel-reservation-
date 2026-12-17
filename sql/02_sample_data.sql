USE harborstay_hotel;

START TRANSACTION;

INSERT INTO guests (guest_id, first_name, last_name, email, phone) VALUES
(1,'Amira','Hassan','amira@example.com','+00-555-0101'),
(2,'Liam','Brown','liam@example.com','+00-555-0102'),
(3,'Sofia','Martinez','sofia@example.com','+00-555-0103'),
(4,'Noah','Khan','noah@example.com','+00-555-0104'),
(5,'Emma','Wilson','emma@example.com','+00-555-0105'),
(6,'Yusuf','Ali','yusuf@example.com','+00-555-0106'),
(7,'Maya','Patel','maya@example.com','+00-555-0107'),
(8,'Lucas','Chen','lucas@example.com','+00-555-0108');

INSERT INTO room_types (room_type_id,type_name,max_guests,base_rate) VALUES
(1,'Standard',2,80.00),
(2,'Deluxe',3,125.00),
(3,'Family',4,165.00),
(4,'Suite',2,210.00);

INSERT INTO rooms (room_id,room_number,room_type_id,floor_number,operational_status) VALUES
(1,'101',1,1,'IN_SERVICE'),
(2,'102',1,1,'IN_SERVICE'),
(3,'201',2,2,'IN_SERVICE'),
(4,'202',2,2,'IN_SERVICE'),
(5,'301',3,3,'IN_SERVICE'),
(6,'302',3,3,'MAINTENANCE'),
(7,'401',4,4,'IN_SERVICE'),
(8,'402',4,4,'IN_SERVICE');

INSERT INTO reservations
(reservation_id,guest_id,room_id,check_in,check_out,guest_count,nightly_rate,status,booked_at) VALUES
(1,1,1,'2026-12-01','2026-12-04',2,80.00,'CHECKED_OUT','2026-11-20 10:00:00'),
(2,2,3,'2026-12-03','2026-12-06',2,125.00,'CHECKED_OUT','2026-11-22 11:00:00'),
(3,3,5,'2026-12-15','2026-12-19',4,165.00,'CHECKED_IN','2026-11-25 09:00:00'),
(4,4,2,'2026-12-18','2026-12-20',1,80.00,'CONFIRMED','2026-12-01 14:00:00'),
(5,5,7,'2026-12-20','2026-12-23',2,210.00,'CONFIRMED','2026-12-02 13:00:00'),
(6,6,4,'2026-12-18','2026-12-21',2,125.00,'CANCELLED','2026-12-03 15:00:00'),
(7,7,1,'2026-12-10','2026-12-12',1,80.00,'CHECKED_OUT','2026-11-28 10:00:00'),
(8,8,8,'2026-12-16','2026-12-19',2,210.00,'CHECKED_IN','2026-12-01 09:30:00'),
(9,2,3,'2026-12-22','2026-12-25',3,125.00,'CONFIRMED','2026-12-05 12:00:00'),
(10,1,4,'2026-12-05','2026-12-07',2,120.00,'CHECKED_OUT','2026-11-18 08:30:00');

INSERT INTO services (service_id,service_name,current_price) VALUES
(1,'Breakfast',15.00),
(2,'Airport Transfer',35.00),
(3,'Laundry',12.00),
(4,'Spa Treatment',60.00);

INSERT INTO reservation_services (reservation_id,service_id,quantity,unit_price) VALUES
(1,1,2,15.00),
(2,2,1,35.00),
(3,1,4,15.00),
(3,3,2,12.00),
(5,4,2,60.00),
(7,1,1,15.00),
(8,1,2,15.00),
(8,2,1,35.00),
(10,3,1,12.00);

INSERT INTO payments (payment_id,reservation_id,amount,method,status,payment_date) VALUES
(1,1,270.00,'CARD','COMPLETED','2026-12-04 11:00:00'),
(2,2,410.00,'CARD','COMPLETED','2026-12-06 11:00:00'),
(3,3,300.00,'CARD','COMPLETED','2026-12-15 14:00:00'),
(4,3,200.00,'BANK_TRANSFER','COMPLETED','2026-12-16 09:00:00'),
(5,4,80.00,'CARD','PENDING','2026-12-01 14:00:00'),
(6,5,250.00,'CARD','COMPLETED','2026-12-02 13:00:00'),
(7,7,175.00,'CASH','COMPLETED','2026-12-12 10:00:00'),
(8,8,300.00,'CARD','COMPLETED','2026-12-16 15:00:00'),
(9,9,100.00,'CARD','FAILED','2026-12-05 12:00:00'),
(10,10,252.00,'CARD','COMPLETED','2026-12-07 10:00:00');

COMMIT;
