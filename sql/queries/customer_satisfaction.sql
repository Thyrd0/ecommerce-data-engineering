-- Indicadores generales de satisfacción del cliente
SELECT
    COUNT(*) AS total_reviews,
    ROUND(AVG(review_score), 2) AS average_rating,

    COUNT(*) FILTER (
        WHERE review_score >= 4
    ) AS positive_reviews,

    COUNT(*) FILTER (
        WHERE review_score = 3
    ) AS neutral_reviews,

    COUNT(*) FILTER (
        WHERE review_score <= 2
    ) AS negative_reviews,

    COUNT(*) FILTER (
        WHERE has_comment = TRUE
    ) AS reviews_with_comments,

    COUNT(*) FILTER (
        WHERE has_comment = FALSE
    ) AS reviews_without_comments,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE review_score >= 4
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS positive_review_rate,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE review_score <= 2
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS negative_review_rate,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE has_comment = TRUE
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS comment_rate

FROM gold.fact_order_reviews;


-- Distribucion por calificacion
SELECT
    review_score,
    COUNT(*) AS total_reviews,

    ROUND(
        100.0 * COUNT(*) /
        NULLIF(SUM(COUNT(*)) OVER (), 0),
        2
    ) AS review_percentage,

    COUNT(*) FILTER (
        WHERE has_comment = TRUE
    ) AS reviews_with_comments

FROM gold.fact_order_reviews
GROUP BY review_score
ORDER BY review_score DESC;

-- Distribución por satisfacción
WITH satisfaction AS (
    SELECT
        CASE
            WHEN review_score >= 4 THEN 'Positive'
            WHEN review_score = 3 THEN 'Neutral'
            ELSE 'Negative'
        END AS satisfaction_level
    FROM gold.fact_order_reviews
)

SELECT
    satisfaction_level,
    COUNT(*) AS total_reviews,

    ROUND(
        100.0 * COUNT(*) /
        NULLIF(SUM(COUNT(*)) OVER (), 0),
        2
    ) AS percentage

FROM satisfaction
GROUP BY satisfaction_level
ORDER BY total_reviews DESC;

-- Evolución mensual de satisfacción
WITH monthly_reviews AS (
    SELECT
        DATE_TRUNC('month', d.full_date)::date
            AS period,

        COUNT(*) AS total_reviews,
        AVG(f.review_score) AS average_rating,

        100.0 * COUNT(*) FILTER (
            WHERE f.review_score >= 4
        ) / COUNT(*) AS positive_review_rate

    FROM gold.fact_order_reviews f

    JOIN gold.dim_dates d
        ON f.review_creation_date_key = d.date_key

    GROUP BY 1
)

SELECT
    current_month.period,
    current_month.total_reviews,

    ROUND(
        current_month.average_rating, 2
    ) AS average_rating,

    ROUND(
        current_month.positive_review_rate, 2
    ) AS positive_review_rate,

    ROUND(
        current_month.average_rating -
        previous_month.average_rating, 2
    ) AS rating_mom_change,

    ROUND(
        100.0 *
        (current_month.total_reviews -
         previous_month.total_reviews) /
        NULLIF(previous_month.total_reviews, 0),
        2
    ) AS reviews_mom_growth

FROM monthly_reviews current_month

LEFT JOIN monthly_reviews previous_month
    ON previous_month.period =
       (current_month.period - INTERVAL '1 month')::date

ORDER BY current_month.period;

-- Satisfacción por estado del cliente
SELECT
    c.customer_state,
    COUNT(*) AS total_reviews,
    ROUND(AVG(f.review_score), 2) AS average_rating,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE f.review_score >= 4
        ) / COUNT(*),
        2
    ) AS positive_review_rate

FROM gold.fact_order_reviews f

JOIN gold.dim_customers c
    ON f.customer_key = c.customer_key

GROUP BY c.customer_state
ORDER BY total_reviews DESC;