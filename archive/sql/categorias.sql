WITH categorias AS(
SELECT ca.category_id AS id_categoria, ca.name AS nombre_categoria, SUM(p.amount) AS total_facturado, COUNT(DISTINCT f.film_id) AS cantidad_peliculas, COUNT(r.rental_id) AS cantidad_alquileres, AVG(p.amount) AS ticket_promedio
FROM category ca
JOIN film_category fc
	ON fc.category_id = ca.category_id
JOIN film f
	ON f.film_id = fc.film_id
JOIN inventory i
	ON i.film_id = f.film_id
JOIN rental r
	ON r.inventory_id = i.inventory_id
JOIN payment p
	ON p.rental_id = r.rental_id
GROUP BY ca.category_id, ca.name
),
total_recaudado_peliculas AS(
SELECT SUM(amount) AS total_recaudado
FROM payment
),
ranking_categorias AS(
SELECT *, (total_facturado * 100) / total_recaudado AS porcentaje_sobre_total, row_number() OVER(ORDER BY total_facturado DESC) AS ranking
FROM categorias
CROSS JOIN total_recaudado_peliculas
),
peliculas_categoria AS(
SELECT f.title AS pelicula, c.category_id AS id_categoria, c.name AS nombre_categoria, COUNT(r.rental_id) AS cantidad_alquiler
FROM film f
JOIN film_category fc
	ON fc.film_id = f.film_id
JOIN category c
	ON fc.category_id = c.category_id
JOIN inventory i
	ON i.film_id = f.film_id
JOIN rental r
	ON r.inventory_id = i.inventory_id
GROUP BY f.title, f.film_id, c.category_id, c.name
),
ranking_peliculas_categoria AS(
SELECT *, row_number() OVER(partition by id_categoria ORDER BY cantidad_alquiler DESC) AS ranking
FROM peliculas_categoria
),
top_ranking_peliculas_categoria AS(
SELECT *
FROM ranking_peliculas_categoria
WHERE ranking = 1
),
clientes_categoria AS(
SELECT CONCAT(c.first_name, " ", c.last_name) AS nombre_cliente, ca.category_id AS id_categoria, ca.name AS nombre_categoria, SUM(p.amount) AS gasto
FROM customer c
JOIN rental r
	ON r.customer_id = c.customer_id
JOIN payment p
	ON p.rental_id = r.rental_id
JOIN inventory i
	ON i.inventory_id = r.inventory_id
JOIN film f
	ON f.film_id = i.film_id
JOIN film_category fc
	ON fc.film_id = f.film_id
JOIN category ca
	ON fc.category_id = ca.category_id
GROUP BY c.customer_id, c.first_name, c.last_name, ca.category_id, ca.name
),
ranking_clientes_categoria AS(
SELECT *, row_number() OVER(partition by id_categoria ORDER BY gasto DESC) AS ranking
FROM clientes_categoria
),
top_ranking_clientes_categoria AS(
SELECT *
FROM ranking_clientes_categoria
WHERE ranking = 1
)

SELECT rc.id_categoria, rc.nombre_categoria, rc.total_facturado, rc.porcentaje_sobre_total, rc.ranking, rc.tp.pelicula, rc.cantidad_peliculas, rc.cantidad_alquileres, rc.ticket_promedio, tc.nombre_cliente
FROM ranking_categorias rc
JOIN top_ranking_peliculas_categoria tp
	ON rc.id_categoria = tp.id_categoria
JOIN top_ranking_clientes_categoria tc
	ON rc.id_categoria = tc.id_categoria
ORDER BY rc.ranking;