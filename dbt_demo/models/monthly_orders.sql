{{ config(materialized='table')}}

{% set statuses = ['placed', 'shipped', 'completed', 'returned_pending', 'returned']%}

WITH transformed_orders AS (
    SELECT
        order_id,
        DATE_TRUNC("month", order_date) AS order_month,
        status,
    FROM {{ref("stg_orders")}}
),

final AS (
    SELECT
        order_month,
        {% for status in statuses %}
            COUNT(
                CASE WHEN status = '{{status}}'
                THEN order_id
                END
            ) AS {{status}}_count{% if not loop.last%},{%endif%}
        {% endfor %}
    FROM transformed_orders
    GROUP BY order_month
    ORDER BY order_month
)

SELECT * FROM final