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
FROM film 
	JOIN inventory USING (film_id) 
    JOIN rental USING (inventory_id)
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

-- Solución
SELECT DISTINCT actor_id, first_name, last_name -- En actor_id necesito poner DISTINCT para contar solo una vez a los actores o GROUP BY para agrupar por ellos y que salgan solo una vez.
FROM actor
	JOIN film_actor USING (actor_id)
WHERE film_id IN 
	(SELECT film_id
	 FROM inventory 
		JOIN rental USING (inventory_id)
	 GROUP BY film_id
	 HAVING COUNT(rental_id) >= 30)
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
	(SELECT film_id 
     FROM film_actor 
	 WHERE actor_id IN 
		(SELECT actor_id 
		 FROM film_actor 
			 JOIN film USING (film_id) 
		 GROUP BY actor_id 
		 HAVING AVG(length) > 130));

-- Solución 
SELECT inventory_id, film_id, store_id
FROM inventory
WHERE inventory_id IN 
	(SELECT inventory_id
	 FROM inventory 
	 WHERE film_id IN 
		(SELECT film_id 
         FROM film_actor 
         WHERE actor_id IN 
			(SELECT actor_id 
			 FROM film_actor 
				 JOIN film USING (film_id) 
			 GROUP BY actor_id 
			 HAVING AVG(length) > 130)))
ORDER BY film_id, store_id, inventory_id;

-- Solución más limpia (elimino ("SELECT inventory_id FROM inventory WHERE film_id IN") de la linea 88-90 dado que es una vuelta innecesaria dado que la tabla "inventory" ya contiene film_id. 
SELECT inventory_id, film_id, store_id
FROM inventory
WHERE film_id IN 
		(SELECT film_id 
         FROM film_actor 
		 WHERE actor_id IN 
			(SELECT actor_id 
			 FROM film_actor 
				 JOIN film USING (film_id) 
			 GROUP BY actor_id 
			 HAVING AVG(length) > 130))
ORDER BY film_id, store_id, inventory_id;

-- Solución (CON WITH)
WITH copias_peliculas_con_actores_con_duracion_media_mayor_130 AS (SELECT inventory_id, film_id, store_id
																   FROM inventory 
																   WHERE film_id IN 
																		(SELECT film_id 
																		 FROM film_actor 
																		 WHERE actor_id IN 
																			(SELECT actor_id 
																			 FROM film_actor 
																				 JOIN film USING (film_id) 
																			 GROUP BY actor_id 
																			 HAVING AVG(length) > 130)))
SELECT *
FROM copias_peliculas_con_actores_con_duracion_media_mayor_130
ORDER BY film_id, store_id, inventory_id;

-- Solución clase
SELECT DISTINCT inventory_id, film_id, store_id
FROM inventory
	JOIN film USING (film_id)
    JOIN film_actor USING (film_id)
WHERE actor_id IN (SELECT actor_id
				   FROM film_actor
						JOIN film USING (film_id)
				   GROUP BY actor_id
                   HAVING AVG(length) > 130)
ORDER BY film_id, store_id, inventory_id;

## Ejercicio 3:

/* Para cada clasificación por edades (rating) presente en el catálogo, muestra rating,
minimo_actores, maximo_actores y numero_peliculas. Los dos primeros valores son el
menor y el mayor número de actores distintos en el reparto de una película de esa
clasificación; el último es su número de títulos. Cada película cuenta una vez, tenga o
no inventario o alquileres; las películas sin reparto tienen cero actores. Si hay películas
con rating nulo, reúne esas películas en una fila propia. No muestres clasificaciones sin
películas. Ordena primero la fila de valor nulo si existe y después las clasificaciones en el
orden de Sakila: G, PG, PG-13, R y NC-17. */

-- películas por rating
SELECT rating, COUNT(film_id)
FROM film
GROUP BY rating;

-- actores por película
SELECT film_id, rating, COUNT(actor_id) AS num_actores
FROM film 
	LEFT JOIN film_actor USING (film_id)
GROUP BY film_id;

-- Solución (agrupar por rating)
SELECT rating, MIN(num_actores) AS minimo_actores, MAX(num_actores) AS maximo_actores, COUNT(film_id) AS numero_peliculas 
FROM (SELECT film_id, rating, COUNT(actor_id) AS num_actores
	  FROM film 
			LEFT JOIN film_actor USING (film_id)
	  GROUP BY film_id) AS actores_por_pelicula
GROUP BY rating
ORDER BY rating; -- No entiendo lo de ordena primero la fila de valor nulo si existe.

-- Solución (CON WITH)
WITH num_actores_por_peli_en_rating AS (SELECT film_id, rating, COUNT(actor_id) AS num_actores
							  FROM film_actor 
								  RIGHT JOIN film USING (film_id)
							  GROUP BY film_id)
SELECT film.rating, MIN(num_actores), MAX(num_actores), COUNT(film_id)
FROM film 
	LEFT JOIN num_actores_por_peli_en_rating USING (film_id)
GROUP BY rating
ORDER BY rating;

-- RECETA: Cuando quieras agrupar después de haber agrupado, probablemente se necesite una subconsulta en el FROM.

## Ejercicio 4:

/* Para cada categoría registrada, muestra category_id, name, recaudacion y coste_copias.
recaudacion es la suma de los pagos asociados a los alquileres de sus películas, por
todas las copias y tiendas; los pagos sin rental_id no se atribuyen a ninguna categoría.
coste_copias es la suma del replacement_cost de cada ejemplar físico de esas películas,
contando una vez cada inventory_id, aunque nunca se haya alquilado. Una película
perteneciente a varias categorías aporta sus pagos y copias una vez a cada categoría.
Incluye las categorías sin películas, sin copias o sin pagos, con cero en la magnitud
correspondiente. Muestra una fila por categoría, ordenada por category_id. */

-- Recaudación por categoría
SELECT name, SUM(amount) AS recaudacion
FROM category 
	LEFT JOIN film_category USING (category_id) 
    LEFT JOIN inventory USING (film_id) 
    LEFT JOIN rental USING (inventory_id) 
    LEFT JOIN payment USING (rental_id)
GROUP BY category_id;

-- Coste de copias por categoría (Mediante RIGHT JOIN para conservar las películas que no tienen inventory)
SELECT SUM(replacement_cost)
FROM category 
	RIGHT JOIN film_category USING (category_id)
    RIGHT JOIN film USING (film_id)
    RIGHT JOIN inventory USING (film_id)
GROUP BY category_id; 

-- Solución
SELECT c_fuera.category_id, c_fuera.name, COALESCE(recaudacion, 0) AS recaudacion, COALESCE(coste_copias, 0) AS coste_copias
FROM category c_fuera
	LEFT JOIN (SELECT c_dentro1.category_id, c_dentro1.name, SUM(p.amount) AS recaudacion
			   FROM category c_dentro1
					LEFT JOIN film_category fc_dentro1 USING (category_id) 
					LEFT JOIN inventory i_dentro1 USING (film_id) 
					LEFT JOIN rental r USING (inventory_id) 
					LEFT JOIN payment p USING (rental_id)
			   GROUP BY c_dentro1.category_id) AS recaudacion_por_categoria USING (category_id)
	LEFT JOIN (SELECT c_dentro2.category_id, SUM(f.replacement_cost) AS coste_copias
			   FROM category c_dentro2
					RIGHT JOIN film_category fc_dentro2 USING (category_id)
					RIGHT JOIN film f USING (film_id)
					RIGHT JOIN inventory i_dentro2 USING (film_id)
			   GROUP BY category_id) AS coste_copias_por_categoria USING (category_id)
ORDER BY c_fuera.category_id;