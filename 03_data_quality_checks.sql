-- ============================================================
-- DATA QUALITY CHECKS — TPCH_SF1
-- ============================================================

-- 1. Null value check
SELECT
    COUNT(*) AS total_orders,
    COUNT_IF(O_ORDERKEY IS NULL)      AS null_orderkey,
    COUNT_IF(O_CUSTKEY IS NULL)       AS null_custkey,
    COUNT_IF(O_ORDERSTATUS IS NULL)   AS null_orderstatus,
    COUNT_IF(O_TOTALPRICE IS NULL)    AS null_totalprice,
    COUNT_IF(O_ORDERDATE IS NULL)     AS null_orderdate,
    COUNT_IF(O_ORDERPRIORITY IS NULL) AS null_orderpriority,
    COUNT_IF(O_CLERK IS NULL)         AS null_clerk,
    COUNT_IF(O_SHIPPRIORITY IS NULL)  AS null_shippriority,
    COUNT_IF(O_COMMENT IS NULL)       AS null_comment
FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.ORDERS;

-- 2. Duplicate order key check
SELECT O_ORDERKEY, COUNT(*) AS occurrences
FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.ORDERS
GROUP BY O_ORDERKEY
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 10;

-- 3. Price vs line items integrity (floating-point rounding investigation)
WITH lineitem_totals AS (
    SELECT
        L_ORDERKEY,
        SUM(L_EXTENDEDPRICE * (1 - L_DISCOUNT) * (1 + L_TAX)) AS calculated_total
    FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.LINEITEM
    GROUP BY L_ORDERKEY
)
SELECT
    COUNT(*) AS total_orders_checked,
    COUNT_IF(ABS(o.O_TOTALPRICE - lt.calculated_total) > 0.01) AS mismatched_orders,
    MAX(ABS(o.O_TOTALPRICE - lt.calculated_total)) AS max_difference,
    AVG(ABS(o.O_TOTALPRICE - lt.calculated_total)) AS avg_difference
FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.ORDERS o
JOIN lineitem_totals lt ON o.O_ORDERKEY = lt.L_ORDERKEY;

-- 4. Referential integrity: orphan line items
SELECT COUNT(*) AS orphan_lineitems
FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.LINEITEM l
LEFT JOIN SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.ORDERS o ON l.L_ORDERKEY = o.O_ORDERKEY
WHERE o.O_ORDERKEY IS NULL;

-- 5. Referential integrity: orphan orders
SELECT COUNT(*) AS orphan_orders
FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.ORDERS o
LEFT JOIN SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.CUSTOMER c ON o.O_CUSTKEY = c.C_CUSTKEY
WHERE c.C_CUSTKEY IS NULL;
