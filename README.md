# Análisis SQL del e-commerce brasileño (Olist)

Serie de 8 consultas SQL sobre el dataset público de [Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), un marketplace brasileño con ~100 mil pedidos entre 2016 y 2018. El objetivo fue responder preguntas de negocio concretas, aumentando la dificultad técnica de a una herramienta por consulta.

- **Motor:** SQLite
- **Herramientas:** DB Browser for SQLite, Visual Studio Code
- **Dataset:** Brazilian E-Commerce Public Dataset by Olist (Kaggle)

## Objetivo

Entender qué se vende, cómo evolucionan las ventas y dónde se pierden clientes.

## Preparación de los datos

- Importé 6 CSV como tablas en SQLite.
- Corregí las tablas que se importaron sin nombres de columna.
- Consideré solo pedidos entregados (`delivered`) y, para las ventas, solo el precio de los productos, sin costo de envío.

## Estructura del repositorio

```
portfolio/
├── sql/
│   ├── 01_estado_pedidos.sql
│   ├── 02_ventas_por_mes.sql
│   ├── 03_categorias.sql
│   ├── 04_estados.sql
│   ├── 05_entregas_resenas.sql
│   ├── 06_recompra.sql
│   ├── 07_variacion_mensual.sql
│   └── 08_participacion.sql
├── img/
└── README.md
```

## Tablas utilizadas

| Tabla | Para qué se usó |
|---|---|
| `orders` | Estado, fechas de compra, entrega y fecha estimada de cada pedido |
| `order_items` | Precio de cada ítem vendido |
| `products` | Categoría de cada producto |
| `customers` | Estado del cliente y `customer_unique_id` (identifica a la persona real) |
| `reviews` | Puntaje de reseña (`review_score`, de 1 a 5) |

## Resumen: pregunta y técnica de cada consulta

| # | Pregunta de negocio | Técnica SQL nueva |
|---|---|---|
| 01 | ¿Cuántos pedidos hay en cada estado? | `COUNT`, `GROUP BY`, `MIN`/`MAX` |
| 02 | ¿Cómo evolucionan las ventas mes a mes? | `JOIN`, `strftime`, filtros por fecha |
| 03 | ¿Qué categorías venden más? | Múltiples `JOIN`, `ORDER BY`, `LIMIT` |
| 04 | ¿Qué estados de Brasil concentran las ventas? | `JOIN` con `customers`, `SUM`, `ROUND` |
| 05 | ¿Las entregas tardías reciben peores reseñas? | `CASE WHEN`, `AVG` |
| 06 | ¿Qué porcentaje de clientes recompra? | `WITH` (CTE) |
| 07 | ¿Cuánto crecen o caen las ventas respecto del mes anterior? | `LAG` (función de ventana) |
| 08 | ¿Qué porcentaje de las ventas aporta cada categoría? | `SUM() OVER ()` |

---

## Detalle de cada consulta

### 01. Estado de los pedidos (`01_estado_pedidos.sql`)

**Consulta:** [`sql/01_estado_pedidos.sql`](sql/01_estado_pedidos.sql)

**Pregunta:** ¿Cuántos pedidos hay en cada estado y en qué período se registraron?

**Enfoque:** agrupé por `order_status`, conté los pedidos y obtuve la primera y última fecha de compra con `MIN` y `MAX`.

**Resultado:** COMPLETAR (por ejemplo: qué porcentaje del total son pedidos `delivered` y cuáles son los estados minoritarios como `canceled` o `unavailable`).

**Decisión que tomó el resto del análisis:** a partir de acá, las consultas de ventas se limitan a pedidos con estado `delivered`, para no contar pedidos cancelados o que nunca se entregaron.

---

### 02. Ventas por mes (`02_ventas_por_mes.sql`)

**Consulta:** [`sql/02_ventas_por_mes.sql`](sql/02_ventas_por_mes.sql)

**Pregunta:** ¿Cómo evolucionó la actividad mes a mes?

**Enfoque:** `strftime('%Y-%m', order_purchase_timestamp)` para agrupar por mes, `JOIN` con `order_items` y `COUNT(DISTINCT order_id)` para no duplicar pedidos con varios ítems. Filtré pedidos `delivered` desde `2017-01-01`, porque 2016 tiene muy pocos registros y distorsiona la serie.

**Resultado:** las ventas crecieron durante 2017, con un pico en noviembre (posiblemente por Black Friday). En 2018 dejaron de crecer.

---

### 03. Categorías más vendidas (`03_categorias.sql`)

**Consulta:** [`sql/03_categorias.sql`](sql/03_categorias.sql)

**Pregunta:** ¿Qué categorías de producto generan más pedidos e ingresos?

**Enfoque:** `JOIN` entre `orders`, `order_items` y `products`, agrupando por `product_category_name`, ordenado por pedidos y limitado al top 10.

**Resultado:** COMPLETAR (top 3 categorías y su volumen).

---

### 04. Ventas por estado (`04_estados.sql`)

**Consulta:** [`sql/04_estados.sql`](sql/04_estados.sql)

**Pregunta:** ¿De qué estados de Brasil vienen las ventas?

**Enfoque:** `JOIN` con `customers` para obtener `customer_state`, con pedidos distintos e ingresos totales por estado, ordenados por ventas.

**Resultado:** COMPLETAR (estado líder, por ejemplo SP, y cuánto concentran los 3 primeros).

---

### 05. Entregas tardías y reseñas (`05_entregas_resenas.sql`)

**Consulta:** [`sql/05_entregas_resenas.sql`](sql/05_entregas_resenas.sql)

**Pregunta:** ¿Las entregas tardías reciben peores reseñas?

**Enfoque:** clasifiqué cada pedido con un `CASE WHEN` según si el cliente lo recibió después de la fecha estimada, y comparé cantidad de pedidos y reseña promedio de cada grupo.

**Resultado:**

| entrega | pedidos | reseña promedio |
|---|---|---|
| a tiempo | 89.451 | COMPLETAR |
| tardío | 6.381 | COMPLETAR |

Alrededor del 6,7% de los pedidos llegó tarde. COMPLETAR con la conclusión: diferencia de puntaje entre ambos grupos.

**Cuidados que tuve:**
- Filtré por `order_delivered_customer_date IS NOT NULL`. Sin ese filtro, un pedido sin fecha de entrega cae en el `ELSE` y se clasificaría como "a tiempo" por error.
- Comparé fechas con `date()` en ambos lados, porque la fecha estimada viene con hora 00:00:00.
- Un pedido puede tener más de una reseña: `COUNT(DISTINCT order_id)` cuenta pedidos, y `AVG` promedia reseñas.

---

### 06. Tasa de recompra (`06_recompra.sql`)

**Consulta:** [`sql/06_recompra.sql`](sql/06_recompra.sql)

**Pregunta:** ¿Qué porcentaje de clientes compró más de una vez? (solo pedidos entregados)

**Enfoque:** una CTE cuenta los pedidos entregados de cada persona y la consulta final calcula el porcentaje.

**Resultado:**

| clientes | recompradores | % recompra |
|---|---|---|
| 93.358 | 2.801 | 3,00% |

**Conclusión:** solo 3 de cada 100 clientes volvió a comprar. Para un e-commerce es una tasa muy baja, lo que sugiere que la mayoría de las ventas dependen de captar clientes nuevos.

**Errores que corregí en el proceso:**
- Agrupar por `customer_id` daba 0 recompradores, porque en Olist ese id cambia en cada pedido. La persona real se identifica con `customer_unique_id`.
- Usar `100.0` en lugar de `100` evita la división entera de SQLite.

---

### 07. Variación mensual (`07_variacion_mensual.sql`)

**Consulta:** [`sql/07_variacion_mensual.sql`](sql/07_variacion_mensual.sql)

**Pregunta:** ¿Cuánto crecieron o cayeron las ventas respecto del mes anterior, en reales y en porcentaje?

**Enfoque:** la consulta 2 dentro de una CTE y `LAG` para traer el valor del mes anterior.

**Resultado:** COMPLETAR (mes de mayor crecimiento, meses de caída y cómo se ve el pico de fin de año).

**Notas:**
- El primer mes devuelve `NULL` porque no tiene mes anterior.
- Los últimos meses del dataset pueden tener pocos pedidos cargados, lo que genera caídas que son un efecto del dato y no del negocio. COMPLETAR: verificá en tu resultado qué meses finales se ven así.

---

### 08. Participación por categoría (`08_participacion.sql`)

**Consulta:** [`sql/08_participacion.sql`](sql/08_participacion.sql)

**Pregunta:** ¿Qué porcentaje de las ventas totales representa cada categoría?

**Enfoque:** agrupé las ventas por categoría en una CTE y calculé el porcentaje con `SUM(...) OVER ()`, que obtiene el total general sin colapsar las filas. El `LIMIT` se aplica al final: si se usara dentro de la CTE, el total sería el del top 10 y no el de todo el negocio.

**Resultado:** COMPLETAR (top 3 categorías y cuánto representa el top 10 en conjunto).

**Verificación:** sin el `LIMIT`, la suma de `participacion_pct` de todas las categorías da ~100%.

---

## Aprendizajes

- **Definir bien la unidad de análisis.** Contar pedidos, ítems o personas da números distintos. Por eso usé `COUNT(DISTINCT ...)` y `customer_unique_id`.
- **Validar siempre el resultado.** Un promedio de reseñas de 952 millones o un 0% de recompra son señales de un error de columna o de agrupación, no de un dato real.
- **Tener cuidado con los `NULL`.** Una comparación con `NULL` no es verdadera y cae en el `ELSE` de un `CASE`, lo que clasifica mal en silencio.
- **Las CTE hacen las consultas legibles.** Separar el cálculo en pasos facilitó la 06, la 07 y la 08.
- **Las funciones de ventana** (`LAG`, `SUM() OVER`) permiten comparar cada fila con su contexto sin perder detalle.

## Limitaciones

- No hay datos de costos, así que no se puede calcular ganancia.
- Los datos llegan solo hasta 2018.

## Cómo reproducirlo

1. Descargar el dataset desde [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) e importar los CSV a una base SQLite con DB Browser for SQLite.
2. Abrir la pestaña **Execute SQL**.
3. Ejecutar cada archivo de la carpeta `sql/` en orden.

Los nombres de tablas y columnas pueden variar según cómo se haya importado el dataset (por ejemplo `reviews` en lugar de `order_reviews`).

## Autor

- Valentin Justel
- Github: https://github.com/Valentin-Justel5
