-- Monthly revenue trend with Month-over-Month growth rate (last 2 years)
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('MONTH', O_ORDERDATE) AS order_month,
        SUM(O_TOTALPRICE) AS monthly_revenue
    FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.ORDERS
    GROUP BY order_month
),
with_growth AS (
    SELECT
        order_month,
        monthly_revenue,
        LAG(monthly_revenue) OVER (ORDER BY order_month) AS prev_month_revenue,
        ROUND(
            (monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY order_month))
            / NULLIF(LAG(monthly_revenue) OVER (ORDER BY order_month), 0) * 100,
            2
        ) AS mom_growth_pct
    FROM monthly_revenue
)
SELECT *
FROM with_growth
WHERE order_month >= (SELECT MAX(order_month) FROM monthly_revenue) - INTERVAL '24 MONTHS'
ORDER BY order_month;
