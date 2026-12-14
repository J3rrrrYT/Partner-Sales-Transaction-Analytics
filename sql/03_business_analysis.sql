USE partner_analytics;

-- =============================================
-- PROJECT: PARTNER SALES & TRANSACTION ANALYTICS
-- DATA SOURCE: SYNTHETIC BUSINESS DATA
-- REPORTING PERIOD: JAN - DEC 2025
-- CURRENCY: INR
-- =============================================


-- 01. EXECUTIVE KPI SUMMARY

SELECT
    COUNT(*) AS total_transactions,
    SUM(transaction_amount) AS total_transaction_value,
    SUM(CASE WHEN transaction_status = 'Completed'
        THEN transaction_amount ELSE 0 END)
        AS completed_value,
    ROUND(AVG(transaction_amount), 2)
        AS average_transaction_value,
    ROUND(
        100.0 * SUM(transaction_status = 'Completed')
        / COUNT(*), 2
    ) AS completion_rate,
    ROUND(
        100.0 * SUM(transaction_status = 'Rejected')
        / COUNT(*), 2
    ) AS rejection_rate,
    ROUND(
        100.0 * SUM(transaction_status = 'Pending')
        / COUNT(*), 2
    ) AS pending_rate
FROM transactions;


-- 02. MONTHLY PERFORMANCE TRENDS

SELECT
    DATE_FORMAT(transaction_date, '%Y-%m') AS month,
    COUNT(*) AS total_transactions,
    SUM(transaction_amount) AS transaction_value,
    SUM(CASE WHEN transaction_status = 'Completed'
        THEN transaction_amount ELSE 0 END)
        AS completed_value,
    ROUND(
        100.0 * SUM(transaction_status = 'Completed')
        / COUNT(*), 2
    ) AS completion_rate
FROM transactions
GROUP BY month
ORDER BY month;


-- 03. REGIONAL PERFORMANCE

SELECT
    p.region,
    COUNT(*) AS total_transactions,
    SUM(t.transaction_amount) AS transaction_value,
    SUM(CASE WHEN t.transaction_status = 'Completed'
        THEN t.transaction_amount ELSE 0 END)
        AS completed_value,
    ROUND(
        100.0 * SUM(t.transaction_status = 'Completed')
        / COUNT(*), 2
    ) AS completion_rate,
    ROUND(
        100.0 * SUM(t.transaction_status = 'Rejected')
        / COUNT(*), 2
    ) AS rejection_rate
FROM transactions t
JOIN partners p
    ON t.partner_id = p.partner_id
GROUP BY p.region
ORDER BY completed_value DESC;


-- 04. TOP 10 BUSINESS PARTNERS

SELECT
    p.partner_id,
    p.partner_name,
    p.region,
    COUNT(*) AS completed_transactions,
    SUM(t.transaction_amount) AS completed_value
FROM transactions t
JOIN partners p
    ON t.partner_id = p.partner_id
WHERE t.transaction_status = 'Completed'
GROUP BY p.partner_id, p.partner_name, p.region
ORDER BY completed_value DESC
LIMIT 10;


-- 05. PRODUCT CATEGORY PERFORMANCE

SELECT
    product_category,
    COUNT(*) AS total_transactions,
    SUM(transaction_amount) AS transaction_value,
    SUM(CASE WHEN transaction_status = 'Completed'
        THEN transaction_amount ELSE 0 END)
        AS completed_value,
    ROUND(AVG(transaction_amount), 2)
        AS average_transaction_value
FROM transactions
GROUP BY product_category
ORDER BY completed_value DESC;


-- 06. SLA COMPLIANCE ANALYSIS

SELECT
    product_category,
    COUNT(*) AS processed_transactions,
    SUM(processing_hours <= sla_hours) AS within_sla,
    SUM(processing_hours > sla_hours) AS sla_breaches,
    ROUND(AVG(processing_hours), 2)
        AS average_processing_hours,
    ROUND(
        100.0 * SUM(processing_hours <= sla_hours)
        / COUNT(*), 2
    ) AS sla_compliance_rate
FROM transactions
WHERE processing_hours IS NOT NULL
GROUP BY product_category
ORDER BY sla_compliance_rate;


-- 07. REJECTION ROOT CAUSE ANALYSIS

SELECT
    rejection_reason,
    COUNT(*) AS rejected_transactions,
    SUM(transaction_amount) AS rejected_value,
    ROUND(
        100.0 * COUNT(*) /
        (SELECT COUNT(*)
         FROM transactions
         WHERE transaction_status = 'Rejected'), 2
    ) AS rejection_share
FROM transactions
WHERE transaction_status = 'Rejected'
GROUP BY rejection_reason
ORDER BY rejected_transactions DESC;


-- 08. PENDING TRANSACTION EXPOSURE

SELECT
    p.region,
    COUNT(*) AS pending_transactions,
    SUM(t.transaction_amount) AS pending_value
FROM transactions t
JOIN partners p
    ON t.partner_id = p.partner_id
WHERE t.transaction_status = 'Pending'
GROUP BY p.region
ORDER BY pending_value DESC;


-- 09. PARTNER TYPE PERFORMANCE

SELECT
    p.partner_type,
    COUNT(DISTINCT p.partner_id) AS partner_count,
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN t.transaction_status = 'Completed'
        THEN t.transaction_amount ELSE 0 END)
        AS completed_value,
    ROUND(
        100.0 * SUM(t.transaction_status = 'Completed')
        / COUNT(*), 2
    ) AS completion_rate
FROM transactions t
JOIN partners p
    ON t.partner_id = p.partner_id
GROUP BY p.partner_type
ORDER BY completed_value DESC;


-- 10. MONTH-OVER-MONTH GROWTH

WITH monthly_performance AS (
    SELECT
        DATE_FORMAT(transaction_date, '%Y-%m') AS month,
        SUM(CASE WHEN transaction_status = 'Completed'
            THEN transaction_amount ELSE 0 END)
            AS completed_value
    FROM transactions
    GROUP BY month
),
growth_analysis AS (
    SELECT
        month,
        completed_value,
        LAG(completed_value) OVER (ORDER BY month)
            AS previous_month_value
    FROM monthly_performance
)
SELECT
    month,
    completed_value,
    previous_month_value,
    ROUND(
        100.0 * (completed_value - previous_month_value)
        / NULLIF(previous_month_value, 0), 2
    ) AS mom_growth_percentage
FROM growth_analysis
ORDER BY month;