-- Consulta 1. Indicadores generales
SELECT
    COUNT(*) AS payment_transactions,
    COUNT(DISTINCT order_id) AS paid_orders,
    ROUND(SUM(payment_value), 2) AS total_payments,
    ROUND(AVG(payment_value), 2) AS average_payment,
    ROUND(
        SUM(payment_value) /
        COUNT(DISTINCT order_id),
        2
    ) AS average_payment_per_order
FROM gold.fact_order_payments;


-- Consulta 2. Distribución por tipo de pago
SELECT
    payment_type,
    COUNT(*) AS transactions,
    COUNT(DISTINCT order_id) AS paid_orders,
    ROUND(SUM(payment_value), 2) AS total_payments,
    ROUND(AVG(payment_value), 2) AS average_payment,
    ROUND(
        100.0 * SUM(payment_value) /
        NULLIF(SUM(SUM(payment_value)) OVER (), 0),
        2
    ) AS payment_share
FROM gold.fact_order_payments
GROUP BY payment_type
ORDER BY total_payments DESC;


-- Consulta 3. Distribución por número de cuotas
SELECT
    payment_installments,
    COUNT(*) AS transactions,
    ROUND(SUM(payment_value), 2) AS total_payments,
    ROUND(AVG(payment_value), 2) AS average_payment
FROM gold.fact_order_payments
WHERE payment_type = 'credit_card'
  AND payment_installments >= 1
GROUP BY payment_installments
ORDER BY payment_installments;


-- Consulta 4. Promedio de número de cuotas para pagos con tarjeta de crédito
SELECT
    ROUND(AVG(payment_installments), 2)
        AS average_credit_card_installments
FROM gold.fact_order_payments
WHERE payment_type = 'credit_card'
  AND payment_installments >= 1;


-- Consulta 5. Crecimiento mensual de pagos
WITH monthly_payments AS (
    SELECT
        DATE_TRUNC('month', d.full_date)::date AS period,
        COUNT(*) AS transactions,
        SUM(f.payment_value) AS total_payments
    FROM gold.fact_order_payments f
    JOIN gold.dim_dates d
        ON f.date_key = d.date_key
    GROUP BY 1
)
SELECT
    current_month.period,
    current_month.transactions,
    ROUND(current_month.total_payments, 2)
        AS total_payments,
    ROUND(previous_month.total_payments, 2)
        AS previous_month_payments,
    ROUND(
        100.0 *
        (current_month.total_payments -
         previous_month.total_payments) /
        NULLIF(previous_month.total_payments, 0),
        2
    ) AS mom_growth
FROM monthly_payments current_month
LEFT JOIN monthly_payments previous_month
    ON previous_month.period =
       (current_month.period - INTERVAL '1 month')::date
ORDER BY current_month.period;