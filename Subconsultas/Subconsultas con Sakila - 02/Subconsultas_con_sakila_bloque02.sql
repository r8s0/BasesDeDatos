use sakila;
# SUBCONSULTAS CON SAKILA

-- BLOQUE 2 DE SUBCONSULTAS

## Ejercicio 1:

/* Obtén los actores que hayan participado en al menos una película alquilada 30 veces o
más en total. Cuenta cada rental_id una vez, en cualquier tienda y tanto si está devuelto
como si no. Muestra actor_id, first_name y last_name, una sola vez por actor aunque
varias de sus películas cumplan la condición. Las películas sin alquileres no cumplen.
Ordena por last_name, first_name y actor_id. */

-- Peliculas con 30 o más alquileres.
SELECT film_id
FROM film JOIN inventory USING (film_id) JOIN rental USING (inventory_id)
GROUP BY film_id
HAVING COUNT(rental_id) >= 30;

-- Actores que salen en las películas con más de 30 alquileres. 

SELECT actor_id
FROM film_actor
WHERE film_id IN 
	(SELECT film_id
	FROM film JOIN inventory USING (film_id) JOIN rental USING (inventory_id)
	GROUP BY film_id
	HAVING COUNT(rental_id) >= 30)
GROUP BY actor_id;

-- Resultado.
SELECT actor_id, first_name, last_name
FROM actor
WHERE actor_id IN 
	(SELECT actor_id
	FROM film_actor
	WHERE film_id IN 
		(SELECT film_id
		FROM inventory JOIN rental USING (inventory_id)
		GROUP BY film_id
		HAVING COUNT(rental_id) >= 30))
ORDER BY last_name, first_name, actor_id;

## Ejercicio 2:

/* Obtén las copias físicas de películas en cuyo reparto participe al menos un actor cuya
filmografía tenga una duración media estrictamente superior a 130 minutos. Para calcular la 
media de un actor, cuenta cada uno de sus títulos una vez, aunque no tenga copias ni 
alquileres, e ignora duraciones nulas; un actor sin duración conocida no cumple.
Muestra inventory_id, film_id y store_id, una fila por copia, aunque varios actores del
título cumplan la condición. Incluye las copias nunca alquiladas. Ordena por film_id,
store_id e inventory_id. */

-- 1) Actores con duración media superior a 130 minutos.
SELECT actor_id 
FROM film_actor 
	JOIN film USING (film_id) 
GROUP BY actor_id 
HAVING AVG(length) > 130;

-- 2) Películas en las que salen los actores con duración media superior a 130 minutos.
SELECT film_id 
FROM film_actor 
WHERE actor_id IN 
	(SELECT actor_id 
	FROM film_actor 
		JOIN film USING (film_id) 
	GROUP BY actor_id 
	HAVING AVG(length) > 130);
    
-- 3) Qué copias tienen las películas en las que salen los actores con duración media superior a 130 minutos.
SELECT inventory_id
FROM inventory 
WHERE film_id IN 
	(SELECT film_id FROM film_actor WHERE actor_id IN 
		(SELECT actor_id 
		FROM film_actor 
			JOIN film USING (film_id) 
		GROUP BY actor_id 
		HAVING AVG(length) > 130));

-- Resultado. 
SELECT inventory_id, film_id, store_id
FROM inventory
WHERE inventory_id IN 
	(SELECT inventory_id
	FROM inventory 
	WHERE film_id IN 
		(SELECT film_id FROM film_actor WHERE actor_id IN 
			(SELECT actor_id 
			FROM film_actor 
				JOIN film USING (film_id) 
			GROUP BY actor_id 
			HAVING AVG(length) > 130)))
ORDER BY film_id, store_id, inventory_id;

-- Resultado más limpio (elimino (SELECT inventory_id FROM inventory WHERE film_id IN) de la linea 86-88 dado que es una vuelta innecesaria. 
SELECT inventory_id, film_id, store_id
FROM inventory
WHERE film_id IN 
		(SELECT film_id FROM film_actor WHERE actor_id IN 
			(SELECT actor_id 
			FROM film_actor 
				JOIN film USING (film_id) 
			GROUP BY actor_id 
			HAVING AVG(length) > 130))
ORDER BY film_id, store_id, inventory_id;