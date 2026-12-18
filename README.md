# HarborStay — Hotel Reservation Management Database

A fictional single-property hotel reservation system created for B103 Databases & Big Data using MySQL 8.0.16 or newer and InnoDB.

The database manages guests, room categories, rooms, reservations, payments, and optional services. Monetary values are illustrative EUR amounts; dates and customer records are fictional.

## Setup (MySQL Workbench)

1. Open MySQL Workbench and connect to your MySQL Server.
2. Open `sql/01_schema.sql` using File > Open SQL Script; execute the whole script using the lightning-bolt button. This creates the dedicated `harborstay_hotel` schema, seven tables, one view and a booking procedure.
3. Refresh the Schemas panel and expand the schema.
4. Open and run `sql/02_sample_data.sql` once against the fresh schema.
5. Open `sql/05_validation.sql` and run its active statements. Compare the returned values to the expected results below.
6. Open `sql/03_queries.sql`; highlight and execute individual numbered queries to inspect their result grids. Q1 is a transaction containing several statements, so run the whole Q1 block together. Highlight Q3's SET statements together with its SELECT.
7. Open and run the active statements in `sql/04_booking_demo.sql`. It creates and removes a temporary demonstration booking. For each negative test, uncomment and run only that CALL, confirming that the intended error appears. Do not leave the negative calls uncommented for the normal run.

Run the schema and seed scripts once on a fresh database. Re-running them without resetting the dedicated schema will produce duplicate-object or duplicate-key errors. To start over, back up any wanted data and remove only the project schema before repeating the setup; do not delete unrelated databases.

The stored procedure starts and commits its own transaction; call it independently rather than inside a transaction that contains unrelated work.

## Repository layout

| Path | Purpose |
|---|---|
| sql/01_schema.sql | Tables, keys, checks, indexes, billing view and booking procedure |
| sql/02_sample_data.sql | Reproducible fictional demonstration data |
| sql/03_queries.sql | Eleven query demonstrations, including the four CRUD operations |
| sql/04_booking_demo.sql | Successful booking and rejection cases |
| sql/05_validation.sql | Row-count, booking-overlap, capacity and constraint checks |
| diagrams/HarborStay_ERD.png | ER diagram |
| diagrams/HarborStay_ERD.pdf | Printable ER diagram |
| diagrams/harborstay_erd.dot | Editable Graphviz diagram source |
| docs/expected_results.md | Expected results and testing evidence checklist |
| docs/report_draft.md | Report draft to finalize after real execution |
| docs/video_demo.md | Suggested video demonstration sequence |

## Design

- One guest may book many reservations; each reservation has one responsible guest and one room.
- One room type classifies multiple rooms.
- One room can be reserved repeatedly on different non-overlapping dates.
- A reservation may have multiple payment records and multiple types of extra service.
- A many-to-many relationship between reservations and services is implemented using `reservation_services` with a composite primary key.
- Room base rates and service list prices are separate from historical transaction rates.
- `v_reservation_summary` pre-aggregates payments and optional services separately, avoiding duplicate amounts when a reservation has several payments and several service lines.
- The recommended booking interface is `sp_create_reservation`, which checks the stay dates, room status, capacity and overlap. It locks the room row during a booking transaction so concurrent calls for one room serialize. Direct inserts or later changes to booking dates can bypass these cross-row checks; restricting direct writes and adding a controlled rescheduling workflow are future improvements.
- The check-out day is not occupied: consecutive reservations may meet at the same date.
- Cancelled reservations do not block availability or create charges in the summary. A real hotel would also need cancellation fees and refund accounting, which are outside this project's scope.

## Demonstration checks

| Check | Expected |
|---|---|
| Guests / room types / rooms | 8 / 4 / 8 |
| Reservations / payments | 10 / 10 |
| Services / reservation-service rows | 4 / 9 |
| Available rooms for 18–20 December 2026, two guests | 101, 201, 202, 401 |
| Completed payment total | 2,157.00 |
| Active outstanding accounts | 5 |
| Overlapping non-cancelled seed reservations | 0 |
| Over-capacity seed reservations | 0 |

Expected values were independently cross-checked for the sample dataset using a SQLite-compatible translation of the relevant SQL. This is not a substitute for running the original SQL in MySQL. Capture actual MySQL Workbench output and test the stored procedure and MySQL-specific constraints before submission.

## Project video

Video demonstration: [https://youtu.be/K_8wZaLjvnA]

GitHub repository: [https://github.com/steves1200/harbor-stay-hotel-reservation-]
