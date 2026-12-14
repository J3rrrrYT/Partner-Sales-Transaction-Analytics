USE partner_analytics;

CREATE OR REPLACE VIEW vw_partner_performance AS

SELECT
    t.transaction_id,
    t.partner_id,
    p.partner_name,
    p.region,
    p.partner_type,
    p.onboarding_date,
    p.status AS partner_status,
    t.transaction_date,
    YEAR(t.transaction_date) AS reporting_year,
    MONTH(t.transaction_date) AS reporting_month,
    DATE_FORMAT(t.transaction_date, '%Y-%m')
        AS month_year,
    t.product_category,
    t.transaction_amount,
    t.transaction_status,
    t.processing_hours,
    t.sla_hours,
    t.rejection_reason,

    CASE
        WHEN t.transaction_status = 'Completed'
        THEN t.transaction_amount
        ELSE 0
    END AS completed_value,

    CASE
        WHEN t.transaction_status = 'Pending'
        THEN t.transaction_amount
        ELSE 0
    END AS pending_value,

    CASE
        WHEN t.transaction_status = 'Rejected'
        THEN t.transaction_amount
        ELSE 0
    END AS rejected_value,

    CASE
        WHEN t.processing_hours IS NULL
        THEN 'Not Evaluated'
        WHEN t.processing_hours <= t.sla_hours
        THEN 'Within SLA'
        ELSE 'SLA Breached'
    END AS sla_status,

    CASE
        WHEN t.processing_hours > t.sla_hours
        THEN t.processing_hours - t.sla_hours
        WHEN t.processing_hours IS NULL
        THEN NULL
        ELSE 0
    END AS sla_delay_hours,

    CASE
        WHEN t.transaction_status = 'Completed'
        THEN 1 ELSE 0
    END AS completed_flag,

    CASE
        WHEN t.transaction_status = 'Rejected'
        THEN 1 ELSE 0
    END AS rejected_flag,

    CASE
        WHEN t.transaction_status = 'Pending'
        THEN 1 ELSE 0
    END AS pending_flag

FROM transactions t
INNER JOIN partners p
    ON t.partner_id = p.partner_id;

SELECT COUNT(*) AS reporting_records
FROM vw_partner_performance;