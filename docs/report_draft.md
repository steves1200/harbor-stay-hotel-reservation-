# HarborStay: Hotel Reservation Management Database
**B103 — Databases & Big Data**

Student name: [Your full name]
Student ID: [Your student ID]
GitHub repository: [Repository URL]
Video demonstration: [Accessible video URL]

DRAFT — replace the placeholders and verify the results in MySQL before exporting the final PDF. Do not submit this draft unchanged.

## 1. Introduction

A hotel must manage information about customers, rooms, reservations, payments and optional services. Storing these records separately without maintaining their relationships can cause duplicated data, incorrect billing and double bookings. HarborStay is a relational database for a fictional single-property hotel. Its purpose is to organize booking information, support routine database operations and help hotel staff obtain reliable information about room availability, outstanding accounts and booking demand.

The project uses MySQL with the InnoDB storage engine. Its objectives are to create a normalized schema with appropriate constraints; store realistic sample records; demonstrate CRUD and advanced SQL queries; apply indexes to frequently searched columns; and implement a controlled booking operation that rejects invalid reservations. The project focuses on the database, not a web interface or payment gateway.

## 2. System design

The design comprises seven tables: guests, room_types, rooms, reservations, payments, services and reservation_services. Guests contains customer contact details, with a unique email to reduce duplicate registrations. Room_types defines category, capacity and current price, while rooms identifies individual numbered rooms and their operational status. Reservations connects guests to rooms and records check-in, check-out, guest count, agreed nightly rate and status. Payments allows one reservation to have several payments. Services defines optional extras, and reservation_services associates specific extras and quantities with each reservation.

[Insert the ER diagram from diagrams/HarborStay_ERD.png.]

The relationships are one-to-many from guests to reservations, room types to rooms, rooms to reservations, and reservations to payments. Reservations and services have a many-to-many relationship, resolved through reservation_services. The latter uses reservation_id and service_id together as its primary key, ensuring a service appears once per reservation with its quantity.

### Normalization

First normal form is addressed by using atomic fields, one record per row, and primary keys rather than repeating service or payment columns. Second normal form is addressed by placing quantities and their agreed unit prices in the junction table, where they depend on the full reservation-service key. Other tables use single-column primary keys. Third normal form is addressed by separating room type details from individual rooms, guest contact details from reservations, and current service prices from purchased services. This reduces update anomalies and unnecessary duplication.

The agreed nightly rate and unit service price are stored historically rather than recalculated from current list prices. They represent prices at the time of the individual transaction: updating a room type's base rate or a service's current price should not change past charges.

## 3. Implementation

The database is created through five SQL scripts. The first defines the schema, keys, integrity constraints, indexes, billing view and booking procedure. The second populates eight guests, four room types, eight rooms, ten reservations, ten payments, four services and nine reservation-service records. The third contains database query demonstrations; the fourth covers booking tests; the fifth validates the sample data. The dataset is fictional and fixed so that expected outcomes are repeatable.

Primary keys distinguish records, while foreign keys prevent references to nonexistent guests, rooms, reservations and services. Unique constraints prevent duplicate email addresses, room numbers and category or service names. CHECK constraints reject non-positive monetary amounts, guest counts or quantities and reject a checkout date that is not after check-in. Enumerated statuses represent a defined set of operational, booking and payment states. DECIMAL columns store money rather than floating-point values.

The booking procedure checks date ordering, operational room status and guest capacity before creating a reservation. It also checks that the requested date interval does not overlap any non-cancelled reservation. Using strict comparisons allows one guest to check in on the same day another guest checks out. A room row is locked within a transaction so simultaneous calls to the booking procedure for that room serialize. This procedure is the recommended insertion interface; the schema alone does not prevent overlap if a reservation is inserted directly or later rescheduled.

The billing view calculates nights, accommodation cost, service cost, completed payments and remaining balance. Services and payments are first aggregated independently. Joining both groups directly to reservations without aggregation would multiply rows when a reservation has several services and payments, potentially overstating financial totals.

Indexes support searches for reservations by room and dates, guest histories, arrival schedules and completed payments by reservation. A composite room/date index starts with room_id, the equality filter used when testing availability. In a small dataset the optimizer may prefer a full scan; the index is a design choice for a larger workload, not a proven speed improvement without larger-scale benchmarking.

## 4. Results

[Replace this note and insert authentic Workbench screenshots/results after running the scripts. Expected values below were independently calculated and should be confirmed using native MySQL.]

The CRUD demonstration creates a temporary guest, reads its record, changes its phone number and deletes it. This illustrates all four operations without changing the permanent sample data. A multi-table join connects guest details, room numbers, room types and reservations.

The availability query searches for a room for two guests from 18 to 20 December 2026. The expected rooms are 101, 201, 202 and 401. Room 302 is unavailable due to maintenance; the cancelled reservation for room 202 does not block availability; room 401 can be offered because its next reservation begins on the requested checkout date.

The billing summary is expected to show nine non-cancelled reservations. For example, reservation 3 has four nights at EUR 165 (EUR 660), EUR 84 in services and EUR 500 of completed payments. The total charge is EUR 744 and the outstanding balance is EUR 244. Pending and failed payments are excluded from paid totals. Across the sample dataset, completed payments are expected to total EUR 2,157. The demand query groups non-cancelled booked room nights by type and is expected to show eight Deluxe, seven Standard, six Suite and four Family nights. These are booked nights, not occupancy percentages.

[Insert S2–S7 results and briefly describe the actual output.]

The procedure should accept a non-overlapping booking, reject overlapping reservations, reject maintenance rooms, and enforce room capacity and valid dates. Additional checks demonstrate primary/foreign-key, unique and check constraints. The original seed data should have no overlapping non-cancelled reservations and no reservations exceeding capacity.

[Insert actual procedure and constraint test evidence. Note which tests passed or failed, and the EXPLAIN output observed.]

## 5. Challenges and solutions

[Revise this section to reflect the challenges actually encountered during your development and testing.]

A design challenge is that room availability depends on a date interval, not merely a room's current status. The overlap rule compares existing check-in and check-out dates against the requested period, while excluding cancelled records. Another challenge is accounting for multiple payments and service purchases without double counting. Separate pre-aggregations in the billing view address this issue. Maintaining historic pricing is also important because list prices can change. Storing the agreed prices in transactional records preserves the original charges.

## 6. Conclusion and future work

HarborStay is designed to support routine reservation management, customer records, service charges and payment reporting with relational tables, data integrity rules and reusable SQL queries. Once verified on MySQL, its test evidence can demonstrate whether these features satisfy the project objectives. Future enhancements could add user roles and audit logs, controlled rescheduling and cancellation workflows, support for refunds, group bookings with multiple rooms, and a frontend for hotel staff. Larger synthetic datasets could also be used to evaluate indexing and query performance quantitatively.

## References

[Add only genuine external sources you consulted, formatted in Harvard style as required by the assessment brief. Do not use invented references.]
