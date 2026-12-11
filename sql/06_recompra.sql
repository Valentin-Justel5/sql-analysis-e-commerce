WITH pedidos_por_cliente AS (
    SELECT c.customer_unique_id AS cliente,
           COUNT(DISTINCT o.order_id) AS pedidos
    FROM orders o
    JOIN customers c ON o.customer_id= c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT COUNT(*) AS clientes,
       SUM(CASE WHEN pedidos > 1 THEN 1 ELSE 0 END) AS recompradores,
       ROUND(pedidos * 100.0 / cliente, 2) AS pct_recompra
FROM pedidos_por_cliente;