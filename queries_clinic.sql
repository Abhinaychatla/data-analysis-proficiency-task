-- 1. Find the revenue we got from each sales channel in a given year
-- Parameterized for flexibility.

SELECT 
    sales_channel, 
    SUM(amount) as total_revenue
FROM clinic_sales
WHERE EXTRACT(YEAR FROM datetime) = 2021 -- Replace with target year
GROUP BY sales_channel;


-- 2. Find top 10 the most valuable customers for a given year
-- Logic: Aggregate spend per user and sort descending.

SELECT 
    uid, 
    SUM(amount) as total_spend
FROM clinic_sales
WHERE EXTRACT(YEAR FROM datetime) = 2021
GROUP BY uid
ORDER BY total_spend DESC
LIMIT 10;


-- 3. Find month wise revenue, expense, profit, status for a given year
-- Logic: Combine revenue and expenses using a FULL JOIN or individual CTEs.

WITH MonthlyRevenue AS (
    SELECT 
        EXTRACT(MONTH FROM datetime) as month_num,
        SUM(amount) as revenue
    FROM clinic_sales
    WHERE EXTRACT(YEAR FROM datetime) = 2021
    GROUP BY 1
),
MonthlyExpense AS (
    SELECT 
        EXTRACT(MONTH FROM datetime) as month_num,
        SUM(amount) as total_expenses
    FROM expenses
    WHERE EXTRACT(YEAR FROM datetime) = 2021
    GROUP BY 1
)
SELECT 
    r.month_num,
    COALESCE(r.revenue, 0) as revenue,
    COALESCE(e.total_expenses, 0) as expense,
    (COALESCE(r.revenue, 0) - COALESCE(e.total_expenses, 0)) as profit,
    CASE 
        WHEN (COALESCE(r.revenue, 0) - COALESCE(e.total_expenses, 0)) > 0 THEN 'profitable' 
        ELSE 'not-profitable' 
    END as status
FROM MonthlyRevenue r
FULL JOIN MonthlyExpense e ON r.month_num = e.month_num
ORDER BY r.month_num;


-- 4. For each city find the most profitable clinic for a given month
-- Logic: Window function RANK() partitioned by city.

WITH ClinicStats AS (
    SELECT 
        c.cid, 
        c.clinic_name, 
        c.city,
        (SUM(cs.amount) - COALESCE(ex.total_exp, 0)) as clinic_profit
    FROM clinics c
    JOIN clinic_sales cs ON c.cid = cs.cid
    LEFT JOIN (
        SELECT cid, SUM(amount) as total_exp 
        FROM expenses 
        WHERE EXTRACT(MONTH FROM datetime) = 9 AND EXTRACT(YEAR FROM datetime) = 2021
        GROUP BY cid
    ) ex ON c.cid = ex.cid
    WHERE EXTRACT(MONTH FROM cs.datetime) = 9 AND EXTRACT(YEAR FROM cs.datetime) = 2021
    GROUP BY c.cid, c.clinic_name, c.city, ex.total_exp
),
CityRanking AS (
    SELECT 
        *,
        RANK() OVER(PARTITION BY city ORDER BY clinic_profit DESC) as p_rank
    FROM ClinicStats
)
SELECT city, clinic_name, clinic_profit
FROM CityRanking
WHERE p_rank = 1;


-- 5. For each state find the second least profitable clinic for a given month
-- Logic: ASC ranking to find least profitable, then filtering for rank 2.

WITH ClinicStats AS (
    SELECT 
        c.cid, 
        c.clinic_name, 
        c.state,
        (SUM(cs.amount) - COALESCE(ex.total_exp, 0)) as clinic_profit
    FROM clinics c
    JOIN clinic_sales cs ON c.cid = cs.cid
    LEFT JOIN (
        SELECT cid, SUM(amount) as total_exp 
        FROM expenses 
        WHERE EXTRACT(MONTH FROM datetime) = 9 AND EXTRACT(YEAR FROM datetime) = 2021
        GROUP BY cid
    ) ex ON c.cid = ex.cid
    WHERE EXTRACT(MONTH FROM cs.datetime) = 9 AND EXTRACT(YEAR FROM cs.datetime) = 2021
    GROUP BY c.cid, c.clinic_name, c.state, ex.total_exp
),
StateRanking AS (
    SELECT 
        *,
        RANK() OVER(PARTITION BY state ORDER BY clinic_profit ASC) as p_rank
    FROM ClinicStats
)
SELECT state, clinic_name, clinic_profit
FROM StateRanking
WHERE p_rank = 2;
