-- Tabla de hechos: una fila por alquiler (con su pago).
-- Grano: 1 fila = 1 alquiler. Mantiene la misma lógica de JOIN que los SQL anteriores
-- (solo alquileres con pago), por lo que los totales coinciden con los de tu dashboard actual.
SELECT
	r.rental_id AS id_alquiler,
	DATE(r.rental_date) AS fecha_alquiler,
	r.customer_id AS id_cliente,
	i.film_id AS id_pelicula,
	p.amount AS importe
FROM rental r
JOIN payment p
	ON p.rental_id = r.rental_id
JOIN inventory i
	ON i.inventory_id = r.inventory_id
ORDER BY r.rental_id;
