--Query 1 · Booking history — 5 marks
--Return the booking ID, attendee’s name, event ID, event title, ticket quantity, original booking total, and status for every booking. 
--Include cancelled bookings and order by booking ID from lowest to highest.
--Required columns: booking_id, attendee_name, event_id, event_title, tickets_booked, total_price, status
--Use INNER JOIN across all three tables.
SELECT
    b.id AS booking_id,
    u.name AS attendee_name,
    e.id AS event_id,
    e.title AS event_title,
    b.tickets_booked AS tickets_booked,
    b.total_price AS total_price,
    b.status AS status
FROM
    bookings AS b
    INNER JOIN users AS u ON u.id = b.attendee_id
    INNER JOIN events AS e ON e.id = b.event_id
ORDER BY
    b.id ASC;

--Query 2 · Events with no booking history — 4 marks
--Find events that have never received a booking. An event with only cancelled bookings still has booking history. 
--Return the event ID, title, and category in ascending event ID order.
--Required columns: event_id, title, category
--Use NOT EXISTS.
SELECT
    e.id AS event_id,
    e.title AS title,
    e.category AS category
FROM
    events AS e
WHERE
    NOT EXISTS (
        SELECT
            1
        FROM
            bookings AS b
        WHERE
            b.event_id = e.id
    )
ORDER BY
    e.id ASC;

--Query 3 · Available tech events — 3 marks
--Find events in the tech category that have at least one available seat and start on or after 1 February 2027 at 09:00 in Dhaka (2027-02-01 09:00:00+06). 
--Use this fixed cutoff even if you run the query on another day. 
--Return the event ID, title, available seats, and price. Sort by start time, then event ID, both ascending.
--Required columns: event_id, title, available_seats, price
--Use WHERE, AND, and ORDER BY.
SELECT
    e.id AS event_id,
    e.title AS title,
    e.available_seats AS available_seats,
    e.price AS price
FROM
    events AS e
WHERE
    e.category = 'tech'
    AND e.available_seats > 0
    AND e.date >= timestamptz '2027-02-01 09:00:00+06'
ORDER BY
    e.date ASC,
    e.id ASC;

--Query 4 · Ticket sales and revenue — 6 marks
--Report only events with more than two confirmed bookings. 
--For each qualifying event, show its ID, title, number of confirmed bookings, total tickets sold, and revenue from confirmed bookings. 
--Keep events with the same title separate. 
--Show the highest revenue first. If two events have the same revenue, show the smaller event ID first.
--Required columns: event_id, title, confirmed_bookings, tickets_sold, revenue
--Use WHERE, GROUP BY, HAVING, COUNT, and SUM.
SELECT
    e.id AS event_id,
    e.title AS title,
    COUNT(b.id) AS confirmed_bookings,
    SUM(b.tickets_booked) AS tickets_sold,
    SUM(b.total_price) AS revenue
FROM
    events AS e
    INNER JOIN bookings AS b ON b.event_id = e.id
WHERE
    b.status = 'confirmed'
GROUP BY
    e.id,
    e.title
HAVING
    COUNT(b.id) > 2
ORDER BY
    revenue DESC,
    e.id ASC;