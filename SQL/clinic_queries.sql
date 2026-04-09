SELECT
    sales_channel,
    SUM(amount) AS total_revenue
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY sales_channel;


SELECT
    c.uid,
    c.name,
    SUM(cs.amount) AS total_spent
FROM clinic_sales cs
JOIN customer c
    ON cs.uid = c.uid
WHERE YEAR(cs.datetime) = 2021
GROUP BY c.uid, c.name
ORDER BY total_spent DESC
LIMIT 10;

WITH revenue AS (
    SELECT
        MONTH(datetime) AS month_no,
        SUM(amount) AS revenue
    FROM clinic_sales
    WHERE YEAR(datetime) = 2021
    GROUP BY MONTH(datetime)
),
expense AS (
    SELECT
        MONTH(datetime) AS month_no,
        SUM(amount) AS expense
    FROM expenses
    WHERE YEAR(datetime) = 2021
    GROUP BY MONTH(datetime)
)

SELECT
    r.month_no,
    r.revenue,
    e.expense,
    (r.revenue - e.expense) AS profit,
    CASE
        WHEN (r.revenue - e.expense) > 0 THEN 'Profitable'
        ELSE 'Not-Profitable'
    END AS status
FROM revenue r
JOIN expense e
    ON r.month_no = e.month_no
ORDER BY r.month_no;



WITH clinic_profit AS (
    SELECT
        c.city,
        c.cid,
        c.clinic_name,
        SUM(cs.amount) - COALESCE(SUM(e.amount), 0) AS profit,
        RANK() OVER (
            PARTITION BY c.city
            ORDER BY SUM(cs.amount) - COALESCE(SUM(e.amount), 0) DESC
        ) AS profit_rank
    FROM clinics c
    JOIN clinic_sales cs
        ON c.cid = cs.cid
    LEFT JOIN expenses e
        ON c.cid = e.cid
        AND MONTH(e.datetime) = 9
        AND YEAR(e.datetime) = 2021
    WHERE MONTH(cs.datetime) = 9
      AND YEAR(cs.datetime) = 2021
    GROUP BY c.city, c.cid, c.clinic_name
)

SELECT
    city,
    cid,
    clinic_name,
    profit
FROM clinic_profit
WHERE profit_rank = 1;


WITH clinic_profit AS (
    SELECT
        c.state,
        c.cid,
        c.clinic_name,
        SUM(cs.amount) - COALESCE(SUM(e.amount), 0) AS profit,
        DENSE_RANK() OVER (
            PARTITION BY c.state
            ORDER BY SUM(cs.amount) - COALESCE(SUM(e.amount), 0) ASC
        ) AS profit_rank
    FROM clinics c
    JOIN clinic_sales cs
        ON c.cid = cs.cid
    LEFT JOIN expenses e
        ON c.cid = e.cid
        AND MONTH(e.datetime) = 9
        AND YEAR(e.datetime) = 2021
    WHERE MONTH(cs.datetime) = 9
      AND YEAR(cs.datetime) = 2021
    GROUP BY c.state, c.cid, c.clinic_name
)

SELECT
    state,
    cid,
    clinic_name,
    profit
FROM clinic_profit
WHERE profit_rank = 2;