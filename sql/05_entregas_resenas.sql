-- ¿Las entregas tardías reciben peores reseñas? Mostrar, para los pedidos a tiempo y los tardíos, cuántos hay y la reseña promedio.

-- ¿Las entregas tardías reciben peores reseñas?
SELECT CASE
           WHEN date(o.order_delivered_customer_date) > date(o.order_estimated_delivery_date) THEN 'tardío'
           ELSE 'a tiempo'
       END AS entrega,
       COUNT(DISTINCT o.order_id) AS pedidos,
       ROUND(AVG(r.review_score), 2) AS resena_promedio
FROM orders o
JOIN reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY entrega;