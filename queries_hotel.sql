/* 
   Q1: Finding the most recent room booked by every user.
   Note: I used ROW_NUMBER() over RANK() here to ensure we get exactly ONE row 
   even if a user booked two rooms at the exact same second.
*/
SELECT user_id, room_no
FROM (
    SELECT 
        user_id, 
        room_no, 
        ROW_NUMBER() OVER(PARTITION BY user_id ORDER BY booking_date DESC) as last_booking_idx
    FROM bookings
) as temp_table
WHERE last_booking_idx = 1;

-- Q2: Billing summary for November 2021
-- I'm using >= and < for the date range. This is better than BETWEEN because 
-- it's safer for timestamps that include hours/minutes at the end of the day.
SELECT 
    b.booking_id, 
    SUM(bc.item_quantity * i.item_rate) as total_amount
FROM bookings b
JOIN booking_commercials bc ON b.booking_id = bc.booking_id
JOIN items i ON bc.item_id = i.item_id
WHERE b.booking_date >= '2021-11-01' AND b.booking_date < '2021-12-01'
GROUP BY b.booking_id;


-- 3. Get bill_id and bill amount of all the bills raised in October, 2021 having bill amount >1000
-- Logic: GROUP BY bill_id and use HAVING clause for aggregated filtering.

SELECT 
    bill_id, 
    SUM(item_quantity * item_rate) as total_bill_value
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE bc.bill_date >= '2021-10-01' AND bc.bill_date < '2021-11-01'
GROUP BY bill_id
HAVING SUM(item_quantity * item_rate) > 1000;


-- 4. Determine the most ordered and least ordered item of each month of year 2021
-- Logic: Multi-step CTE to aggregate monthly totals first, then rank them.

WITH MonthlyStats AS (
    SELECT 
        EXTRACT(MONTH FROM bc.bill_date) as sales_month,
        bc.item_id,
        SUM(bc.item_quantity) as total_quantity
    FROM booking_commercials bc
    WHERE EXTRACT(YEAR FROM bc.bill_date) = 2021
    GROUP BY 1, 2
),
RankedStats AS (
    SELECT 
        sales_month,
        item_id,
        RANK() OVER(PARTITION BY sales_month ORDER BY total_quantity DESC) as top_rank,
        RANK() OVER(PARTITION BY sales_month ORDER BY total_quantity ASC) as bottom_rank
    FROM MonthlyStats
)
SELECT 
    sales_month,
    MAX(CASE WHEN top_rank = 1 THEN item_id END) as most_ordered_item_id,
    MAX(CASE WHEN bottom_rank = 1 THEN item_id END) as least_ordered_item_id
FROM RankedStats
GROUP BY sales_month
ORDER BY sales_month;


-- Q5: Customers with the 2nd highest monthly bill in 2021.
-- This was tricky; I used DENSE_RANK() so if two people tied for 1st, 
-- someone with the next unique value would actually show up as 2nd.

WITH MonthlySpend AS (
    SELECT 
        b.user_id,
        EXTRACT(MONTH FROM bc.bill_date) as billing_month,
        SUM(bc.item_quantity * i.item_rate) as total_spent
FROM bookings b
    JOIN booking_commercials bc ON b.booking_id = bc.booking_id
    JOIN items i ON bc.item_id = i.item_id
    WHERE EXTRACT(YEAR FROM bc.bill_date) = 2021
    GROUP BY 1, 2
),
RankedSpend AS (
    SELECT 
        *,
        DENSE_RANK() OVER(PARTITION BY billing_month ORDER BY total_spent DESC) as spend_ranking
    FROM MonthlySpend
)
SELECT billing_month, user_id, total_spent
FROM RankedSpend
WHERE spend_ranking = 2;
