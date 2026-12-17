# Video demonstration plan (approximately 4 minutes)

Record your screen with narration, using MySQL Workbench. A webcam is not required by the written brief. Before recording, finish the Workbench tests and ensure the original sample data is present.

| Time | Screen | What to explain in your own words |
|---|---|---|
| 0:00–0:25 | Project name and ER diagram | HarborStay is a MySQL database for hotel bookings, guests, rooms, services and payments. |
| 0:25–1:05 | ER diagram and schema panel | Explain the seven tables, key relationships and junction table. Room types avoid repeating capacity and list-price data. |
| 1:05–1:45 | Guest CRUD and joined reservations | Show creation, retrieval, update and deletion using Q1; show how Q2 joins tables. |
| 1:45–2:20 | Availability query | Demonstrate Q3 and explain the date-overlap rule and cancelled bookings. |
| 2:20–3:05 | Billing view and aggregate | Show a reservation with multiple payments or services; explain the computed bill and outstanding balance, then Q6 or Q7. |
| 3:05–3:45 | Procedure and EXPLAIN | Show a successful booking, overlap rejection and the room/date index. Explain what the actual query plan reports. |
| 3:45–4:00 | Repository and conclusion | Explain what the database achieves and mention a limitation/future improvement. |

Record a practice run before the final take. Show result grids clearly, avoid reading every line of code, and make sure you can explain the SQL yourself.

Upload the video to an accessible platform such as an unlisted YouTube video or OneDrive. Copy its actual viewing link into the GitHub README and on the first page of the final PDF report. Test the link before submission.
