# Expected query results and evidence

The numbers below are calculated from the original sample records and independently cross-checked using a SQLite-compatible adaptation of the SELECT queries. The native MySQL 8 scripts, procedure, EXPLAIN plan and constraints must still be executed in MySQL Workbench.

## Expected outputs

| ID | Demonstration | Expected output |
|---|---|---|
| Q1 | Guest CRUD | Temporary guest created, phone changed, deleted; final count 0 |
| Q2 | Multi-table reservation JOIN | 10 rows with guest, room, dates and status |
| Q3 | Room availability | 101, 201, 202, 401 for two guests, 18–20 Dec 2026 |
| Q4 | Billing summary view | 9 non-cancelled reservations |
| Q5 | Outstanding active accounts | Five accounts: reservations 5, 8, 9, 3, 4 |
| Q6 | Completed receipts by method | December: card 1,782; bank transfer 200; cash 175 |
| Q7 | Room type demand | Deluxe 8 nights; Standard 7; Suite 6; Family 4 |
| Q8 | Services | Breakfast 9 units; laundry 3; transfer 2; spa 2 |
| Q9 | Repeat guests | Amira Hassan and Liam Brown, two bookings each |
| Q10 | Upcoming arrivals | Reservations 4, 5 and 9 |
| Q11 | Optimization | Index list; EXPLAIN may choose a table scan on the small dataset |

## Billing example

Reservation 3: 4 nights × 165 = 660; services = 84; total = 744; completed payments = 500; balance = 244.

## Procedure and constraint tests

| Test | Expected outcome |
|---|---|
| Valid booking for room 102 on 20–22 December | New reservation and 160.00 room charge, then safe cleanup |
| Overlapping booking for room 102 on 19–21 December | Error: room already reserved |
| Booking room 302 while under maintenance | Error: unavailable room |
| Booking room 102 for four guests | Error: capacity exceeded |
| Checkout before check-in | Error: invalid stay dates |
| Insert zero-capacity room type | Check constraint violation |
| Insert room with nonexistent type ID | Foreign key violation |
| Insert a second guest with existing email | Unique constraint violation |

## Screenshot checklist

Capture your own MySQL Workbench screenshots after executing the original scripts:

- [ ] S1: Schema expanded, showing all seven tables, views and stored procedures.
- [ ] S2: Q1 result after UPDATE and the deletion count.
- [ ] S3: Q2 joined reservation list.
- [ ] S4: Q3 available rooms.
- [ ] S5: Q4 invoice view or Q5 outstanding accounts.
- [ ] S6: Q6 payment totals and Q7 aggregate output.
- [ ] S7: Q11 EXPLAIN and index list.
- [ ] S8: Successful stored-procedure call and a separate overlap-rejection error.
- [ ] S9: Validation row counts and/or a deliberate constraint violation.

Include the SQL statement and result grid in the screenshot where possible. Crop unrelated desktop information; do not fabricate screenshots or claim an expected result was observed if MySQL shows something else.
