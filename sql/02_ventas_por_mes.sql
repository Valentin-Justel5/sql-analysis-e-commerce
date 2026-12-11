SELECT strftime('%Y-%m', order_purchase_timestamp) AS mes, COUNT(DISTINCT o.order_id) AS pedidos, SUM(i.price) AS ventas
FROM orders o
JOIN order_items i ON o.order_id = i.order_id
WHERE order_status = 'delivered' AND order_purchase_timestamp >= '2017-01-01'
GROUP BY mes
ORDER BY mes;