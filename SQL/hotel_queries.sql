
SELECT user_id, room_no
FROM (
    SELECT
        user_id,
        room_no,
        booking_date,
        ROW_NUMBER() OVER (
            PARTITION BY user_id
            ORDER BY booking_date DESC
        ) AS rn
    FROM bookings
) t
WHERE rn = 1;

SELECT
    b.booking_id,
    SUM(bc.item_quantity * i.item_rate) AS total_billing_amount
FROM bookings b
JOIN booking_commercials bc
    ON b.booking_id = bc.booking_id
JOIN items i
    ON bc.item_id = i.item_id
WHERE YEAR(b.booking_date) = 2021
  AND MONTH(b.booking_date) = 11
GROUP BY b.booking_id;

SELECT
    bc.bill_id,
    SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i
    ON bc.item_id = i.item_id
WHERE YEAR(bc.bill_date) = 2021
  AND MONTH(bc.bill_date) = 10
GROUP BY bc.bill_id
HAVING SUM(bc.item_quantity * i.item_rate) > 1000;

WITH item_orders AS (
    SELECT
        MONTH(bc.bill_date) AS month_no,
        i.item_name,
        SUM(bc.item_quantity) AS total_quantity,
        RANK() OVER (
            PARTITION BY MONTH(bc.bill_date)
            ORDER BY SUM(bc.item_quantity) DESC
        ) AS most_rank,
        RANK() OVER (
            PARTITION BY MONTH(bc.bill_date)
            ORDER BY SUM(bc.item_quantity) ASC
        ) AS least_rank
    FROM booking_commercials bc
    JOIN items i
        ON bc.item_id = i.item_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY MONTH(bc.bill_date), i.item_name
)

SELECT
    month_no,
    item_name,
    total_quantity,
    CASE
        WHEN most_rank = 1 THEN 'Most Ordered'
        WHEN least_rank = 1 THEN 'Least Ordered'
    END AS item_status
FROM item_orders
WHERE most_rank = 1 OR least_rank = 1
ORDER BY month_no;

WITH monthly_customer_bill AS (
    SELECT
        MONTH(bc.bill_date) AS month_no,
        u.user_id,
        u.name,
        SUM(bc.item_quantity * i.item_rate) AS bill_value,
        DENSE_RANK() OVER (
            PARTITION BY MONTH(bc.bill_date)
            ORDER BY SUM(bc.item_quantity * i.item_rate) DESC
        ) AS bill_rank
    FROM booking_commercials bc
    JOIN bookings b
        ON bc.booking_id = b.booking_id
    JOIN users u
        ON b.user_id = u.user_id
    JOIN items i
        ON bc.item_id = i.item_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY MONTH(bc.bill_date), u.user_id, u.name
)

SELECT
    month_no,
    user_id,
    name,
    bill_value
FROM monthly_customer_bill
WHERE bill_rank = 2
ORDER BY month_no;