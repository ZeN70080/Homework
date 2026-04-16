-- Event Ticket Sales Analysis Queries
-- Three required queries for the assignment

-- Query 1: Display all tickets together with the event name and the user's name
SELECT 
    t.id AS ticket_id,
    u.name AS user_name,
    u.email AS user_email,
    e.name AS event_name,
    e.date AS event_date,
    e.venue AS venue,
    e.price AS price_per_ticket,
    t.quantity AS tickets_purchased,
    (e.price * t.quantity) AS total_cost,
    t.purchase_date
FROM tickets t
JOIN users u ON t.user_id = u.id
JOIN events e ON t.event_id = e.id
ORDER BY t.purchase_date DESC, u.name;

-- Query 2: Show all events that have sold more than 5 tickets
SELECT 
    e.id AS event_id,
    e.name AS event_name,
    e.date AS event_date,
    e.venue AS venue,
    e.price AS price_per_ticket,
    COUNT(t.id) AS number_of_ticket_purchases,
    SUM(t.quantity) AS total_tickets_sold,
    (e.price * SUM(t.quantity)) AS total_revenue
FROM events e
LEFT JOIN tickets t ON e.id = t.event_id
GROUP BY e.id, e.name, e.date, e.venue, e.price
HAVING SUM(t.quantity) > 5
ORDER BY total_tickets_sold DESC;

-- Query 3: Display users who bought tickets costing more than 500 UAH
SELECT DISTINCT
    u.id AS user_id,
    u.name AS user_name,
    u.email AS user_email,
    u.phone AS user_phone,
    COUNT(t.id) AS number_of_purchases,
    SUM(t.quantity) AS total_tickets_bought,
    SUM(e.price * t.quantity) AS total_spent
FROM users u
JOIN tickets t ON u.id = t.user_id
JOIN events e ON t.event_id = e.id
WHERE (e.price * t.quantity) > 500
GROUP BY u.id, u.name, u.email, u.phone
ORDER BY total_spent DESC;
