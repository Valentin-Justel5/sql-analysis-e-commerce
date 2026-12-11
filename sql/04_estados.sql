SELECT c.customer_state AS estado, COUNT(DISTINCT o.order_id) as pedidos, ROUND(SUM(i.price), 2) AS ventas, ROUND(SUM(i.price) / COUNT(DISTINCT o.order_id), 2) AS ticket_promedio
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items i ON o.order_id = i.order_id
Where order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY ventas DESC;