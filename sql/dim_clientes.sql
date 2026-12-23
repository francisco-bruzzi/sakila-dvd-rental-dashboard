-- Dimensión de clientes: una fila por cliente, ahora con país.
SELECT
	c.customer_id AS id_cliente,
	CONCAT(c.first_name, " ", c.last_name) AS nombre_cliente,
	ci.city AS ciudad,
	co.country AS pais
FROM customer c
JOIN address a
	ON a.address_id = c.address_id
JOIN city ci
	ON ci.city_id = a.city_id
JOIN country co
	ON co.country_id = ci.country_id
ORDER BY c.customer_id;
