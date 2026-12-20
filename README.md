# EventHive Event Booking System

## Project Overview
EventHive is a PostgreSQL database project for an event booking platform.  
Organizers publish events with a fixed number of seats and a ticket price, and users book tickets for them. The database answers an organizer's questions, such as which events have never been booked, which tech events still have free seats, and how much each popular event has earned.

Two rules shape the design: one booking can cover several tickets, and a cancelled booking gives its seats back but stays in the booking history.

---

## Design Considerations
- The database has three tables: users, events and bookings.
- Attendees and organizers are stored in the same users table and told apart by a role column. Both can book tickets, but an organizer can only book events run by someone else.
- A user can book the same event more than once, and an event can have many attendees, so attendance is a many-to-many relationship through the bookings table.
- A confirmed booking reduces the event's available seats by the number of tickets booked. A booking is rejected if there are not enough seats left.
- Cancelling a booking restores its seats but keeps the row, so the booking history is never lost. Cancelled bookings are left out of ticket sales and revenue.
- A booking stores its total price at the time of booking. A later change to the event's price does not change old bookings (event 104 went from BDT 300 to BDT 350 after booking 7, and bookings 4 and 7 keep the old price).
- Money is stored as NUMERIC(10,2), so amounts are exact to two decimal places. Event dates use TIMESTAMPTZ, so the time zone is kept.
- Role and booking status use CHECK constraints with a fixed list of allowed values.
- A new event starts with all its seats available. A trigger copies total_seats into available_seats, because a column default cannot refer to another column.
- Every table has created_at and updated_at timestamps. updated_at is refreshed by a trigger whenever a row changes.

---

## Database Tables

### Users Table
Stores everyone who uses EventHive, both attendees and organizers.

Attributes:
- id (Primary Key, auto-generated)
- name (required)
- email (Unique, required)
- password (required, hashed)
- role (attendee or organizer, default attendee)
- created_at, updated_at

---

### Events Table
Stores the events that organizers publish.

Attributes:
- id (Primary Key, auto-generated)
- title (required, not unique because different events can share a title)
- description (required)
- category (required)
- date (start date and time, with time zone)
- location (required)
- total_seats (greater than 0)
- available_seats (between 0 and total_seats, starts equal to total_seats)
- price (0 or more, two decimal places)
- organizer_id (Foreign Key referencing Users, must be an organizer)
- created_at, updated_at

---

### Bookings Table
Stores every booking a user makes. It links users and events.

Attributes:
- id (Primary Key, auto-generated)
- event_id (Foreign Key referencing Events)
- attendee_id (Foreign Key referencing Users)
- tickets_booked (at least 1)
- total_price (two decimal places, fixed at booking time)
- status (confirmed or cancelled, default confirmed)
- created_at, updated_at

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| User → Events | 1:N | N:1 | An organizer can run zero or more events. Each event has one organizer. |
| User → Bookings | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one user. |
| Event → Bookings | 1:N | N:1 | An event can have zero or more bookings. Each booking is for one event. |
| Users ↔ Events | M:N | M:N | A user can attend many events and an event can have many attendees. The bookings table connects them and stores the tickets, total price and status of each booking. |

---

## ERD
[EventHive ERD](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=classic&target=blank&highlight=0000ff&edit=_blank&layers=1&nav=1&dark=auto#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)

---

## queries.sql Explanation

All four queries are in the queries.sql file, in order, and each one is labelled with a comment.

---

### Query 1: INNER JOIN
Requirement:  
Show every booking with the attendee's name and the event's title, including cancelled bookings, sorted by booking ID.

Explanation:  
The bookings table is joined to users through attendee_id and to events through event_id, both with INNER JOIN.  
Every booking has a valid user and a valid event because both foreign keys are required, so no booking is lost.  
total_price comes straight from the bookings table, so booking 4 still shows its original total of 300.00.

---

### Query 2: NOT EXISTS
Requirement:  
Find events that have never received a booking.

Explanation:  
For each event, the subquery searches the bookings table for any row with that event_id.  
NOT EXISTS keeps the event only when nothing is found.  
The subquery does not look at the status, so event 106, whose only booking was cancelled, still has booking history and is not listed.

---

### Query 3: WHERE
Requirement:  
List tech events that still have a free seat and start on or after 1 February 2027 at 09:00 in Dhaka.

Explanation:  
Three conditions are joined with AND: the category is tech, available_seats is above zero, and the date is on or after 2027-02-01 09:00:00+06.  
The +06 offset fixes the cutoff to Dhaka time, so the result does not change with the server's time zone, and >= includes event 103, which starts exactly at the cutoff.  
Event 104 starts later but is sold out, so it is filtered out. The result is sorted by start time, then by event ID.

---

### Query 4: GROUP BY and HAVING
Requirement:  
For events with more than two confirmed bookings, show the number of confirmed bookings, tickets sold and revenue.

Explanation:  
WHERE removes cancelled bookings before the grouping happens, because WHERE filters rows.  
GROUP BY event ID makes one group per event, so the two SQL Bootcamp events (101 and 104) stay separate.  
COUNT counts each event's confirmed bookings, and SUM adds up its tickets and total prices.  
HAVING then removes events with two or fewer confirmed bookings, because HAVING filters groups after COUNT and SUM are calculated. Event 102 has three bookings, but one was cancelled, so it is left out.  
The result is sorted by revenue (highest first), then by event ID.

---

## Key Features
- Three-table design with primary keys, foreign keys and CHECK constraints
- Many-to-many attendance through the bookings table
- Booking total stored at booking time, so price changes do not affect old bookings
- Cancelled bookings kept in the history but left out of sales and revenue
- Use of INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING, COUNT and SUM
- Queries tested in PostgreSQL against the sample dataset (5 users, 7 events, 15 bookings)

---

## Viva Video
https://drive.google.com/file/d/1SDx6QCzzitfvrBuR2sSSMXSHdvBi6I-H/view?usp=drivesdk
https://drive.google.com/file/d/16qoNABdBjs8iUrp9nSeub1hBtr6z0gSA/view?usp=drivesdk
https://drive.google.com/file/d/1T7M_f_x6LUwixXoTsN4uHcsAwE096vn0/view?usp=drivesdk
https://drive.google.com/file/d/1ONV7XWPbES9rcfyuwfBHvlB3YwtkJrVV/view?usp=drivesdk
---

## Conclusion
EventHive shows how an event booking platform can be modelled with three related tables, and how joins, existence checks, filters and grouped reports answer an organizer's questions about bookings, seats and revenue.
