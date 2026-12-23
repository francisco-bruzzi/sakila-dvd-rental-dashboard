WITH ventas_mensuales AS (
SELECT date_format(r.rental_date, "%Y-%m") AS fecha, YEAR(r.rental_date) AS año, MONTH(r.rental_date) AS mes, COUNT(r.rental_id) AS cantidad_alquileres, SUM(p.amount) AS facturacion_total, AVG(p.amount) AS ticket_promedio, COUNT(DISTINCT r.customer_id) AS cantidad_clientes, COUNT(DISTINCT i.film_id) AS cantidad_peliculas_alquiladas
FROM rental r
JOIN payment p
	ON p.rental_id = r.rental_id
JOIN inventory i
	ON i.inventory_id = r.inventory_id
GROUP BY fecha, año, mes
),
rankings AS(
SELECT *, DENSE_RANK() OVER(ORDER BY facturacion_total DESC) AS ranking_facturacion, DENSE_RANK() OVER(ORDER BY cantidad_alquileres DESC) AS ranking_alquiler, (facturacion_total * 100) / SUM(facturacion_total) OVER() AS porcentaje_sobre_total, (facturacion_total / cantidad_clientes) AS gasto_promedio_por_cliente
FROM ventas_mensuales
),
variaciones AS(
SELECT *, LAG(facturacion_total) OVER(ORDER BY fecha) AS facturacion_mes_anterior
FROM rankings
)
SELECT fecha, año, mes, cantidad_alquileres, facturacion_total, porcentaje_sobre_total, ticket_promedio, ranking_facturacion, ranking_alquiler, (facturacion_total - facturacion_mes_anterior) AS variacion_absoluta, ((facturacion_total - facturacion_mes_anterior) / facturacion_mes_anterior) * 100 AS variacion_porcentual, cantidad_clientes, cantidad_peliculas_alquiladas, gasto_promedio_por_cliente
FROM variaciones
ORDER BY fecha;