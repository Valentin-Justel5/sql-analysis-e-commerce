WITH ventas_categoria AS (
    SELECT t.product_category_name_english AS categoria,
           SUM(oi.price) AS ventas
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    JOIN products p ON oi.product_id = p.product_id
    LEFT JOIN product_category_name_translation t
           ON p.product_category_name = t.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY categoria
)
SELECT categoria,
       ROUND(ventas, 2) AS ventas,
       ROUND(ventas * 100.0 / SUM(ventas) OVER (), 2) AS participacion_pct
FROM ventas_categoria
ORDER BY participacion_pct DESC;