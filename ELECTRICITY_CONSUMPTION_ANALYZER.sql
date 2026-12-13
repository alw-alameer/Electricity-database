-- ELECTRICITY CONSUMPTION ANALYZER
-- Electricity Billing & Smart Appliance Consumption System
-- Oracle Database 12c+ / Oracle FreeSQL
--
-- PURPOSE:
-- This user-facing SQL report helps a customer review appliance usage,
-- estimate electricity costs, identify high-consuming appliances, compare
-- two months, and see the best energy-saving alternatives recorded in the DB.
--
-- IMPORTANT:
-- 1. Run oracle_electricity_database.sql once to create the database objects.
--    If the schema is already set up, DO NOT run the setup script again.
-- 2. Use the same Oracle schema that contains the project tables.
-- 3. Add your own customer/appliance usage records before running the reports.
-- 4. Edit the customer ID, report month, previous month, and rate in each
--    PARAMETERS section below.
-- 5. Run each SELECT statement separately in the SQL Worksheet.
--
-- DATA ENTRY GUIDE:
-- First, find available IDs:
SELECT customer_id, customer_name
FROM customers
ORDER BY customer_id;

SELECT appliance_id, appliance_name, power_watt
FROM electrical_appliances
ORDER BY appliance_id;

-- If you need to add a new customer, customize and run this template:
-- INSERT INTO customers (customer_id, customer_name, phone, city)
-- VALUES (4, 'Your Name', 'Your Phone', 'Your City');
-- COMMIT;
--
-- If you need to add a new appliance, customize and run this template:
-- INSERT INTO electrical_appliances
--     (appliance_id, appliance_name, power_watt, category)
-- VALUES (8, 'Your Appliance', 1500, 'Your Category');
-- COMMIT;
--
-- Record one appliance's use for a particular month.
-- Use the first day of the month in usage_month.
-- Repeat for each appliance and for each month you want to compare.
-- INSERT INTO appliance_consumption
--     (customer_id, appliance_id, usage_month, power_watt,
--      hours_per_day, days_used)
-- VALUES (1, 1, DATE '2026-11-01', 2500, 8, 30);
-- COMMIT;
--
-- The monthly kWh value is calculated automatically by the database:
-- (power_watt * hours_per_day * days_used) / 1000.
--
-- ================================================================
-- REPORT 1: MONTHLY APPLIANCE CONSUMPTION & COST
-- ================================================================
-- Edit the customer ID, month, and rate in PARAMETERS.
-- Cost estimates use the project's illustrative rate of 0.18 SAR/kWh.
-- VAT is shown separately at the sample project rate of 15%.

WITH parameters AS (
    SELECT
        1 AS customer_id,
        DATE '2026-10-01' AS report_month,
        0.18 AS rate_sar_per_kwh,
        0.15 AS vat_rate
    FROM dual
),
monthly_usage AS (
    SELECT
        c.customer_id,
        TRUNC(c.usage_month, 'MM') AS usage_month,
        c.appliance_id,
        a.appliance_name,
        SUM(c.monthly_use_kwh) AS monthly_consumption_kwh
    FROM appliance_consumption c
    JOIN electrical_appliances a
      ON a.appliance_id = c.appliance_id
    CROSS JOIN parameters p
    WHERE c.customer_id = p.customer_id
      AND c.usage_month >= TRUNC(p.report_month, 'MM')
      AND c.usage_month < ADD_MONTHS(TRUNC(p.report_month, 'MM'), 1)
    GROUP BY
        c.customer_id,
        TRUNC(c.usage_month, 'MM'),
        c.appliance_id,
        a.appliance_name
),
ranked_alternatives AS (
    SELECT
        appliance_id,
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
    ROW_NUMBER() OVER (
        ORDER BY mu.monthly_consumption_kwh DESC, mu.appliance_id
    ) AS consumption_rank,
    mu.appliance_name,
    ROUND(mu.monthly_consumption_kwh, 3) AS monthly_consumption_kwh,
    ROUND(mu.monthly_consumption_kwh * p.rate_sar_per_kwh, 2)
        AS estimated_cost_before_vat_sar,
    ROUND(mu.monthly_consumption_kwh * p.rate_sar_per_kwh * p.vat_rate, 2)
        AS estimated_vat_sar,
    ROUND(mu.monthly_consumption_kwh * p.rate_sar_per_kwh * (1 + p.vat_rate), 2)
        AS estimated_cost_including_vat_sar,
    NVL(ra.alternative_name, 'No alternative recorded') AS best_recorded_alternative,
    ra.saving_min_percent,
    ra.saving_max_percent,
    CASE
        WHEN ra.alternative_name IS NOT NULL
        THEN ROUND(mu.monthly_consumption_kwh * ra.saving_min_percent / 100, 3)
    END AS estimated_min_saving_kwh,
    CASE
        WHEN ra.alternative_name IS NOT NULL
        THEN ROUND(mu.monthly_consumption_kwh * ra.saving_max_percent / 100, 3)
    END AS estimated_max_saving_kwh,
    CASE
        WHEN ra.alternative_name IS NOT NULL
        THEN ROUND(mu.monthly_consumption_kwh * ra.saving_min_percent / 100
                   * p.rate_sar_per_kwh, 2)
    END AS estimated_min_saving_sar,
    CASE
        WHEN ra.alternative_name IS NOT NULL
        THEN ROUND(mu.monthly_consumption_kwh * ra.saving_max_percent / 100
                   * p.rate_sar_per_kwh, 2)
    END AS estimated_max_saving_sar
FROM monthly_usage mu
CROSS JOIN parameters p
LEFT JOIN ranked_alternatives ra
  ON ra.appliance_id = mu.appliance_id
 AND ra.alternative_rank = 1
ORDER BY consumption_rank;


-- ================================================================
-- REPORT 2: INVESTIGATE AN INCREASE IN THE ELECTRICITY BILL
-- ================================================================
-- Enter the same customer ID and the two months to compare.
-- The report ranks appliances by the change in their recorded consumption
-- and estimated cost. A positive change indicates an increase.

WITH parameters AS (
    SELECT
        1 AS customer_id,
        DATE '2026-09-01' AS previous_month,
        DATE '2026-10-01' AS current_month,
        0.18 AS rate_sar_per_kwh
    FROM dual
),
previous_usage AS (
    SELECT
        c.appliance_id,
        SUM(c.monthly_use_kwh) AS previous_kwh
    FROM appliance_consumption c
    CROSS JOIN parameters p
    WHERE c.customer_id = p.customer_id
      AND c.usage_month >= TRUNC(p.previous_month, 'MM')
      AND c.usage_month < ADD_MONTHS(TRUNC(p.previous_month, 'MM'), 1)
    GROUP BY c.appliance_id
),
current_usage AS (
    SELECT
        c.appliance_id,
        SUM(c.monthly_use_kwh) AS current_kwh
    FROM appliance_consumption c
    CROSS JOIN parameters p
    WHERE c.customer_id = p.customer_id
      AND c.usage_month >= TRUNC(p.current_month, 'MM')
      AND c.usage_month < ADD_MONTHS(TRUNC(p.current_month, 'MM'), 1)
    GROUP BY c.appliance_id
),
ranked_alternatives AS (
    SELECT
        appliance_id,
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
),
comparison AS (
    -- Compare only appliances that have recorded usage in BOTH months.
    -- Missing records are not assumed to mean zero consumption.
    SELECT
        pu.appliance_id,
        pu.previous_kwh,
        cu.current_kwh
    FROM previous_usage pu
    JOIN current_usage cu
      ON cu.appliance_id = pu.appliance_id
)
SELECT
    a.appliance_name,
    ROUND(c.previous_kwh, 3) AS previous_month_kwh,
    ROUND(c.current_kwh, 3) AS current_month_kwh,
    ROUND(c.current_kwh - c.previous_kwh, 3) AS change_in_kwh,
    ROUND((c.current_kwh - c.previous_kwh) * p.rate_sar_per_kwh, 2)
        AS estimated_change_in_cost_sar,
    CASE
        WHEN c.current_kwh > c.previous_kwh THEN 'Consumption Increased'
        WHEN c.current_kwh < c.previous_kwh THEN 'Consumption Decreased'
        ELSE 'No Change'
    END AS consumption_status,
    NVL(ra.alternative_name, 'No alternative recorded') AS best_recorded_alternative,
    ra.saving_min_percent,
    ra.saving_max_percent
FROM comparison c
JOIN electrical_appliances a
  ON a.appliance_id = c.appliance_id
CROSS JOIN parameters p
LEFT JOIN ranked_alternatives ra
  ON ra.appliance_id = c.appliance_id
 AND ra.alternative_rank = 1
ORDER BY estimated_change_in_cost_sar DESC, a.appliance_name;


-- ================================================================
-- REPORT 3: CUSTOMER MONTHLY BILL SUMMARY
-- ================================================================
-- Edit the customer ID and billing month to view the stored bill record.
-- A row appears only if a monthly bill has been entered for that month.

WITH parameters AS (
    SELECT
        1 AS customer_id,
        DATE '2026-10-01' AS billing_month
    FROM dual
)
SELECT
    cu.customer_name,
    b.billing_month,
    b.consumption_kwh,
    b.energy_cost_sar,
    b.vat_sar,
    b.total_sar
FROM monthly_electricity_bills b
JOIN customers cu
  ON cu.customer_id = b.customer_id
CROSS JOIN parameters p
WHERE b.customer_id = p.customer_id
  AND b.billing_month >= TRUNC(p.billing_month, 'MM')
  AND b.billing_month < ADD_MONTHS(TRUNC(p.billing_month, 'MM'), 1)
ORDER BY b.billing_month;
