--  01_estado_pedidos.sql: ¿Cuántos pedidos hay en cada estado? Mostrar también la fecha del primero y del último, de mayor a menor cantidad.

SELECT order_status,                    -- la columna del estado
       COUNT(*) AS pedidos,
       MIN(order_purchase_timestamp) AS desde,      -- función para la fecha más antigua
       MAX(order_purchase_timestamp) AS hasta       -- función para la fecha más reciente
FROM orders
GROUP BY order_status
ORDER BY pedidos DESC;              -- por qué columna y en qué sentido
