# Análisis de ventas de un e-commerce (Olist, Brasil)

## Objetivo
Entender qué se vende, cómo evolucionan las ventas y dónde se pierden clientes.

## Datos y herramientas
- Brazilian E-Commerce Public Dataset by Olist (Kaggle)
- SQLite y DB Browser for SQLite

## Preparación de los datos
- Importé 6 CSV como tablas.
- Corregí tablas importadas sin nombres de columna.
- Consideré solo pedidos entregados, sin costo de envío.

## Análisis
### 1. ¿Cómo evolucionaron las ventas?
[Consulta](sql/02_ventas_por_mes.sql)

![Ventas por mes](img/ventas_por_mes.png)

Las ventas crecieron durante 2017, con pico en noviembre
(posiblemente por Black Friday). En 2018 dejaron de crecer.

## Conclusiones y recomendaciones
(al final)

## Limitaciones
- No hay datos de costos, así que no se puede calcular ganancia.
- Los datos llegan hasta 2018.