WITH peliculas AS (
SELECT f.film_id, f.title AS titulo, c.name AS categoria, COUNT(r.rental_id) AS cantidad_alquileres, SUM(p.amount) AS facturacion_total, AVG(p.amount) AS ticket_promedio, f.length AS duracion, f.rental_rate AS precio_alquiler, f.rental_duration AS duracion_alquiler, f.replacement_cost AS costo_de_reposicion, f.rating AS clasificacion, f.release_year AS año_lanzamiento
FROM film f
JOIN film_category fc
	ON fc.film_id = f.film_id
JOIN category c
	ON c.category_id = fc.category_id
JOIN inventory i
	ON i.film_id = f.film_id
JOIN rental r
	ON r.inventory_id = i.inventory_id
JOIN payment p
	ON r.rental_id = p.rental_id
GROUP BY f.film_id, f.title, c.category_id, c.name
),
rankings AS(
SELECT *, DENSE_RANK() OVER(ORDER BY cantidad_alquileres DESC) AS ranking_alquiler, DENSE_RANK() OVER(ORDER BY facturacion_total DESC) AS ranking_facturacion, (facturacion_total * 100) / SUM(facturacion_total) OVER() AS porcentaje_sobre_total
FROM peliculas
)

SELECT film_id, titulo, categoria, cantidad_alquileres, facturacion_total, ticket_promedio, ranking_facturacion, ranking_alquiler, duracion, precio_alquiler, duracion_alquiler, costo_de_reposicion, clasificacion, año_lanzamiento, porcentaje_sobre_total
FROM rankings;