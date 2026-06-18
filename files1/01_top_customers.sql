-- Top 10 customers by total order value with nation and market segment
SELECT
    c.C_NAME AS customer_name,
    n.N_NAME AS nation,
    c.C_MKTSEGMENT AS market_segment,
    SUM(o.O_TOTALPRICE) AS total_order_value
FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.CUSTOMER c
JOIN SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.ORDERS o ON c.C_CUSTKEY = o.O_CUSTKEY
JOIN SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.NATION n ON c.C_NATIONKEY = n.N_NATIONKEY
GROUP BY c.C_NAME, n.N_NAME, c.C_MKTSEGMENT
ORDER BY total_order_value DESC
LIMIT 10;
