-- Dimensión de películas: una fila por película del catálogo (las 1.000, alquiladas o no).
-- La categoría va dentro de la película (en Sakila cada película tiene una sola categoría).
-- copias_inventario = 0 identifica las películas que nunca se pudieron alquilar.
SELECT
	f.film_id AS id_pelicula,
	f.title AS titulo,
	c.name AS categoria,
	f.rating AS clasificacion,
	f.length AS duracion_min,
	f.rental_rate AS precio_alquiler,
	f.rental_duration AS dias_alquiler,
	f.replacement_cost AS costo_reposicion,
	COUNT(i.inventory_id) AS copias_inventario
FROM film f
JOIN film_category fc
	ON fc.film_id = f.film_id
JOIN category c
	ON c.category_id = fc.category_id
LEFT JOIN inventory i
	ON i.film_id = f.film_id
GROUP BY f.film_id, f.title, c.name, f.rating, f.length, f.rental_rate, f.rental_duration, f.replacement_cost
ORDER BY f.film_id;
