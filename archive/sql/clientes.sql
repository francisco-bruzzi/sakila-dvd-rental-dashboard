WITH clientes AS(
SELECT c.customer_id AS id, CONCAT(c.first_name, " ", c.last_name) AS nombre_cliente, ci.city AS ciudad, COUNT(r.rental_id) AS cantidad_alquileres, SUM(p.amount) AS gasto_total, AVG(p.amount) AS ticket_promedio, MIN(r.rental_date) AS primer_alquiler, MAX(r.rental_date) AS ultimo_alquiler, DATEDIFF(MAX(r.rental_date), MIN(r.rental_date)) AS dias_como_cliente, COUNT(DISTINCT DATE_FORMAT(r.rental_date, "%Y-%m")) AS meses_activos
FROM customer c
JOIN address a
	ON c.address_id = a.address_id
JOIN city ci
	ON a.city_id = ci.city_id
JOIN rental r
	ON r.customer_id = c.customer_id
JOIN payment p
	ON r.rental_id = p.rental_id
GROUP BY c.customer_id, c.first_name, c.last_name),

totales AS(
SELECT COUNT(*) AS total_de_clientes
FROM customer),

ranking_clientes AS(
SELECT *, row_number() OVER(ORDER BY gasto_total DESC) AS ranking
FROM clientes),

categorias_clientes AS (
SELECT *, CASE WHEN ranking <= (total_de_clientes * 0.10) THEN "Top 10%" WHEN ranking <= (total_de_clientes * 0.25) THEN "Top 25%" ELSE "Resto" END AS percentil_cliente, LAG(gasto_total) OVER(ORDER BY ranking) AS gasto_anterior_ranking, CASE WHEN gasto_total < 100 THEN "Bronce" WHEN gasto_total <= 150 THEN "Plata" ELSE "Oro" END AS categoria, SUM(gasto_total) OVER() AS gasto_completo
FROM ranking_clientes
CROSS JOIN totales)

SELECT id, nombre_cliente, ciudad, cantidad_alquileres, gasto_total, ticket_promedio, primer_alquiler, ultimo_alquiler, dias_como_cliente, meses_activos, ranking, percentil_cliente, (gasto_anterior_ranking - gasto_total) AS variacion_gasto_cliente_superior, categoria, (gasto_total / gasto_completo ) * 100 AS porcentaje_del_cliente_sobre_total
FROM categorias_clientes;