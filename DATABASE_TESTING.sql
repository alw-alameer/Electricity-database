-- DATABASE TESTING TOOL
-- Electricity Billing & Smart Appliance Consumption System
-- Compatible with Oracle Database 12c+ / Oracle FreeSQL.
--
-- HOW TO USE:
-- 1. Run oracle_electricity_database.sql successfully in this schema first.
-- 2. Open this file in a SQL Worksheet using the SAME schema.
-- 3. Run the complete script (Run Script / F5, if available).
-- 4. Review the first result set for PASS / FAIL checks.
-- 5. Review the second result set for the top-consuming appliances and
--    their best recorded energy-saving alternatives.
--
-- SAFETY:
-- This file contains SELECT statements only. It does not INSERT, UPDATE,
-- DELETE, CREATE, ALTER, or DROP database objects or records.
--
-- TEST RESULTS:
-- A test may show FAIL if the required tables, constraints, view, or sample
-- data have not been created. Resolve the issue and run this file again.

-- ================================================================
-- PART 1: AUTOMATED DATABASE VALIDATION (PASS / FAIL)
-- ================================================================

SELECT 1 AS test_no,
       'Physical Tables' AS test_name,
       CASE
           WHEN (SELECT COUNT(*)
                 FROM user_tables
                 WHERE table_name IN (
                     'CUSTOMERS',
                     'ELECTRICAL_APPLIANCES',
                     'APPLIANCE_CONSUMPTION',
                     'MONTHLY_ELECTRICITY_BILLS',
                     'ENERGY_SAVING_ALTERNATIVES'
                 )) = 5
           THEN 'PASS' ELSE 'FAIL'
       END AS result,
       'Expected 5 tables; found ' ||
       TO_CHAR((SELECT COUNT(*)
                FROM user_tables
                WHERE table_name IN (
                    'CUSTOMERS',
                    'ELECTRICAL_APPLIANCES',
                    'APPLIANCE_CONSUMPTION',
                    'MONTHLY_ELECTRICITY_BILLS',
                    'ENERGY_SAVING_ALTERNATIVES'
                ))) AS details
FROM dual

UNION ALL

SELECT 2,
       'Appliance Cost View',
       CASE
           WHEN (SELECT COUNT(*)
                 FROM user_views
                 WHERE view_name = 'APPLIANCE_ELECTRICITY_COST_V') = 1
           THEN 'PASS' ELSE 'FAIL'
       END,
       'Expected 1 view; found ' ||
       TO_CHAR((SELECT COUNT(*)
                FROM user_views
                WHERE view_name = 'APPLIANCE_ELECTRICITY_COST_V'))
FROM dual

UNION ALL

SELECT 3,
       'Primary Key Constraints',
       CASE
           WHEN (SELECT COUNT(*)
                 FROM user_constraints
                 WHERE constraint_type = 'P'
                   AND table_name IN (
                       'CUSTOMERS',
                       'ELECTRICAL_APPLIANCES',
                       'APPLIANCE_CONSUMPTION',
                       'MONTHLY_ELECTRICITY_BILLS',
                       'ENERGY_SAVING_ALTERNATIVES'
                   )) = 5
           THEN 'PASS' ELSE 'FAIL'
       END,
       'Expected 5 primary keys; found ' ||
       TO_CHAR((SELECT COUNT(*)
                FROM user_constraints
                WHERE constraint_type = 'P'
                  AND table_name IN (
                      'CUSTOMERS',
                      'ELECTRICAL_APPLIANCES',
                      'APPLIANCE_CONSUMPTION',
                      'MONTHLY_ELECTRICITY_BILLS',
                      'ENERGY_SAVING_ALTERNATIVES'
                  )))
FROM dual

UNION ALL

SELECT 4,
       'Foreign Key Constraints',
       CASE
           WHEN (SELECT COUNT(*)
                 FROM user_constraints
                 WHERE constraint_type = 'R'
                   AND table_name IN (
                       'APPLIANCE_CONSUMPTION',
                       'MONTHLY_ELECTRICITY_BILLS',
                       'ENERGY_SAVING_ALTERNATIVES'
                   )) = 4
           THEN 'PASS' ELSE 'FAIL'
       END,
       'Expected 4 foreign keys; found ' ||
       TO_CHAR((SELECT COUNT(*)
                FROM user_constraints
                WHERE constraint_type = 'R'
                  AND table_name IN (
                      'APPLIANCE_CONSUMPTION',
                      'MONTHLY_ELECTRICITY_BILLS',
                      'ENERGY_SAVING_ALTERNATIVES'
                  )))
FROM dual

UNION ALL

SELECT 5,
       'Referential Integrity',
       CASE
           WHEN (
               (SELECT COUNT(*)
                FROM appliance_consumption c
                LEFT JOIN customers cu
                  ON cu.customer_id = c.customer_id
                LEFT JOIN electrical_appliances a
                  ON a.appliance_id = c.appliance_id
                WHERE cu.customer_id IS NULL
                   OR a.appliance_id IS NULL)
               +
               (SELECT COUNT(*)
                FROM monthly_electricity_bills b
                LEFT JOIN customers cu
                  ON cu.customer_id = b.customer_id
                WHERE cu.customer_id IS NULL)
               +
               (SELECT COUNT(*)
                FROM energy_saving_alternatives e
                LEFT JOIN electrical_appliances a
                  ON a.appliance_id = e.appliance_id
                WHERE a.appliance_id IS NULL)
           ) = 0
           THEN 'PASS' ELSE 'FAIL'
       END,
       'Orphan records found: ' ||
       TO_CHAR(
           (SELECT COUNT(*)
            FROM appliance_consumption c
            LEFT JOIN customers cu
              ON cu.customer_id = c.customer_id
            LEFT JOIN electrical_appliances a
              ON a.appliance_id = c.appliance_id
            WHERE cu.customer_id IS NULL
               OR a.appliance_id IS NULL)
           +
           (SELECT COUNT(*)
            FROM monthly_electricity_bills b
            LEFT JOIN customers cu
              ON cu.customer_id = b.customer_id
            WHERE cu.customer_id IS NULL)
           +
           (SELECT COUNT(*)
            FROM energy_saving_alternatives e
            LEFT JOIN electrical_appliances a
              ON a.appliance_id = e.appliance_id
            WHERE a.appliance_id IS NULL)
       )
FROM dual

UNION ALL

SELECT 6,
       'Consumption Calculation',
       CASE
           WHEN (SELECT COUNT(*) FROM appliance_consumption) > 0
            AND (SELECT COUNT(*)
                 FROM appliance_consumption
                 WHERE ABS(
                     monthly_use_kwh -
                     ROUND((power_watt * hours_per_day * days_used) / 1000, 3)
                 ) > 0.001) = 0
           THEN 'PASS' ELSE 'FAIL'
       END,
       'Usage records: ' ||
       TO_CHAR((SELECT COUNT(*) FROM appliance_consumption)) ||
       '; calculation mismatches: ' ||
       TO_CHAR((SELECT COUNT(*)
                FROM appliance_consumption
                WHERE ABS(
                    monthly_use_kwh -
                    ROUND((power_watt * hours_per_day * days_used) / 1000, 3)
                ) > 0.001))
FROM dual

UNION ALL

SELECT 7,
       'Appliance Cost View Calculation',
       CASE
           WHEN (SELECT COUNT(*) FROM appliance_electricity_cost_v) > 0
            AND (SELECT COUNT(*)
                 FROM appliance_electricity_cost_v
                 WHERE ABS(
                     monthly_cost_sar -
                     ROUND(monthly_use_kwh * rate_sar_per_kwh, 2)
                 ) > 0.01) = 0
           THEN 'PASS' ELSE 'FAIL'
       END,
       'View rows: ' ||
       TO_CHAR((SELECT COUNT(*) FROM appliance_electricity_cost_v)) ||
       '; cost mismatches: ' ||
       TO_CHAR((SELECT COUNT(*)
                FROM appliance_electricity_cost_v
                WHERE ABS(
                    monthly_cost_sar -
                    ROUND(monthly_use_kwh * rate_sar_per_kwh, 2)
                ) > 0.01))
FROM dual

UNION ALL

SELECT 8,
       'VAT Calculation (15%)',
       CASE
           WHEN (SELECT COUNT(*) FROM monthly_electricity_bills) > 0
            AND (SELECT COUNT(*)
                 FROM monthly_electricity_bills
                 WHERE ABS(vat_sar - ROUND(energy_cost_sar * 0.15, 2)) > 0.01) = 0
           THEN 'PASS' ELSE 'FAIL'
       END,
       'Bills checked: ' ||
       TO_CHAR((SELECT COUNT(*) FROM monthly_electricity_bills)) ||
       '; VAT mismatches: ' ||
       TO_CHAR((SELECT COUNT(*)
                FROM monthly_electricity_bills
                WHERE ABS(vat_sar - ROUND(energy_cost_sar * 0.15, 2)) > 0.01))
FROM dual

UNION ALL

SELECT 9,
       'Monthly Bill Total Calculation',
       CASE
           WHEN (SELECT COUNT(*) FROM monthly_electricity_bills) > 0
            AND (SELECT COUNT(*)
                 FROM monthly_electricity_bills
                 WHERE ABS(total_sar - ROUND(energy_cost_sar * 1.15, 2)) > 0.01) = 0
           THEN 'PASS' ELSE 'FAIL'
       END,
       'Bills checked: ' ||
       TO_CHAR((SELECT COUNT(*) FROM monthly_electricity_bills)) ||
       '; total mismatches: ' ||
       TO_CHAR((SELECT COUNT(*)
                FROM monthly_electricity_bills
                WHERE ABS(total_sar - ROUND(energy_cost_sar * 1.15, 2)) > 0.01))
FROM dual

UNION ALL

SELECT 10,
       'One Bill per Customer per Month',
       CASE
           WHEN (SELECT COUNT(*)
                 FROM user_constraints
                 WHERE constraint_name = 'UQ_CUSTOMER_BILLING_MONTH'
                   AND table_name = 'MONTHLY_ELECTRICITY_BILLS'
                   AND constraint_type = 'U') = 1
            AND (SELECT COUNT(*)
                 FROM (
                     SELECT customer_id, billing_month
                     FROM monthly_electricity_bills
                     GROUP BY customer_id, billing_month
                     HAVING COUNT(*) > 1
                 )) = 0
           THEN 'PASS' ELSE 'FAIL'
       END,
       'Checks the unique constraint and duplicate customer-month bills'
FROM dual

UNION ALL

SELECT 11,
       'Energy-Saving Alternative Data',
       CASE
           WHEN (SELECT COUNT(*) FROM energy_saving_alternatives) > 0
            AND (SELECT COUNT(*)
                 FROM energy_saving_alternatives
                 WHERE (example_power_min_w IS NOT NULL
                        AND example_power_max_w IS NOT NULL
                        AND example_power_min_w > example_power_max_w)
                    OR (saving_min_percent IS NOT NULL
                        AND saving_max_percent IS NOT NULL
                        AND saving_min_percent > saving_max_percent)
                    OR (saving_min_percent IS NOT NULL
                        AND saving_min_percent NOT BETWEEN 0 AND 100)
                    OR (saving_max_percent IS NOT NULL
                        AND saving_max_percent NOT BETWEEN 0 AND 100)) = 0
           THEN 'PASS' ELSE 'FAIL'
       END,
       'Alternative records: ' ||
       TO_CHAR((SELECT COUNT(*) FROM energy_saving_alternatives)) ||
       '; invalid ranges: ' ||
       TO_CHAR((SELECT COUNT(*)
                FROM energy_saving_alternatives
                WHERE (example_power_min_w IS NOT NULL
                       AND example_power_max_w IS NOT NULL
                       AND example_power_min_w > example_power_max_w)
                   OR (saving_min_percent IS NOT NULL
                       AND saving_max_percent IS NOT NULL
                       AND saving_min_percent > saving_max_percent)
                   OR (saving_min_percent IS NOT NULL
                       AND saving_min_percent NOT BETWEEN 0 AND 100)
                   OR (saving_max_percent IS NOT NULL
                       AND saving_max_percent NOT BETWEEN 0 AND 100)))
FROM dual

UNION ALL

SELECT 12,
       'Business Rule Constraints',
       CASE
           WHEN (SELECT COUNT(*)
                 FROM user_constraints
                 WHERE constraint_type = 'C'
                   AND constraint_name IN (
                       'CK_APPLIANCE_POWER',
                       'CK_CONSUMPTION_POWER',
                       'CK_HOURS_PER_DAY',
                       'CK_DAYS_USED',
                       'CK_BILL_CONSUMPTION',
                       'CK_BILL_ENERGY_COST',
                       'CK_ALTERNATIVE_POWER',
                       'CK_ALTERNATIVE_SAVING'
                   )) = 8
           THEN 'PASS' ELSE 'FAIL'
       END,
       'Expected 8 named CHECK constraints; found ' ||
       TO_CHAR((SELECT COUNT(*)
                FROM user_constraints
                WHERE constraint_type = 'C'
                  AND constraint_name IN (
                      'CK_APPLIANCE_POWER',
                      'CK_CONSUMPTION_POWER',
                      'CK_HOURS_PER_DAY',
                      'CK_DAYS_USED',
                      'CK_BILL_CONSUMPTION',
                      'CK_BILL_ENERGY_COST',
                      'CK_ALTERNATIVE_POWER',
                      'CK_ALTERNATIVE_SAVING'
                  )))
FROM dual
ORDER BY test_no;


-- ================================================================
-- PART 2: TOP 3 HIGH-CONSUMPTION APPLIANCES & BEST ALTERNATIVES
-- ================================================================
-- Results are ranked separately for each customer and usage month.
-- "Best alternative" means the recorded alternative with the highest
-- maximum estimated saving percentage for that appliance.
-- Savings are estimates based on the alternative percentages in the table
-- and the project's illustrative rate of 0.18 SAR per kWh.

WITH appliance_usage AS (
    SELECT
        c.customer_id,
        TRUNC(c.usage_month, 'MM') AS usage_month,
        c.appliance_id,
        a.appliance_name,
        SUM(c.monthly_use_kwh) AS total_monthly_kwh
    FROM appliance_consumption c
    JOIN electrical_appliances a
      ON a.appliance_id = c.appliance_id
    GROUP BY
        c.customer_id,
        TRUNC(c.usage_month, 'MM'),
        c.appliance_id,
        a.appliance_name
),
ranked_usage AS (
    SELECT
        customer_id,
        usage_month,
        appliance_id,
        appliance_name,
        total_monthly_kwh,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id, usage_month
            ORDER BY total_monthly_kwh DESC, appliance_id
        ) AS consumption_rank
    FROM appliance_usage
),
ranked_alternatives AS (
    SELECT
        appliance_id,
        alternative_id,
        alternative_name,
        saving_min_percent,
        saving_max_percent,
        ROW_NUMBER() OVER (
            PARTITION BY appliance_id
            ORDER BY
                saving_max_percent DESC NULLS LAST,
                saving_min_percent DESC NULLS LAST,
                alternative_id
        ) AS alternative_rank
    FROM energy_saving_alternatives
)
SELECT
    ru.customer_id,
    TO_CHAR(ru.usage_month, 'YYYY-MM') AS usage_month,
    ru.consumption_rank,
    ru.appliance_name,
    ROUND(ru.total_monthly_kwh, 3) AS monthly_consumption_kwh,
    NVL(ra.alternative_name, 'No alternative recorded') AS best_alternative,
    ra.saving_min_percent,
    ra.saving_max_percent,
    CASE
        WHEN ra.alternative_id IS NOT NULL
        THEN ROUND(ru.total_monthly_kwh * ra.saving_min_percent / 100, 3)
    END AS estimated_min_saving_kwh,
    CASE
        WHEN ra.alternative_id IS NOT NULL
        THEN ROUND(ru.total_monthly_kwh * ra.saving_max_percent / 100, 3)
    END AS estimated_max_saving_kwh,
    CASE
        WHEN ra.alternative_id IS NOT NULL
        THEN ROUND(ru.total_monthly_kwh * ra.saving_min_percent / 100 * 0.18, 2)
    END AS estimated_min_saving_sar,
    CASE
        WHEN ra.alternative_id IS NOT NULL
        THEN ROUND(ru.total_monthly_kwh * ra.saving_max_percent / 100 * 0.18, 2)
    END AS estimated_max_saving_sar
FROM ranked_usage ru
LEFT JOIN ranked_alternatives ra
  ON ra.appliance_id = ru.appliance_id
 AND ra.alternative_rank = 1
WHERE ru.consumption_rank <= 3
ORDER BY ru.customer_id, ru.usage_month, ru.consumption_rank;
