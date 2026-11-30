use sakila;
## CONSULTA 21 - Copias en la tienda 1

# Con LEFT JOIN, muestra las películas PG o PG-13 que tienen menos de tres copias en la tienda 1. 
# Incluye las que tienen cero copias en esa tienda, aunque tengan copias en la otra. 
# Columnas: film_id, title, rating, num_ejemplares. Orden: Menor número de copias primero. En caso de empate, por título de A a Z.

/* film -> inventory */

/* Consulta que prepara las peliculas que tienen menos de 3 copias en la tienda 1*/
SELECT film_id, title, COUNT(inventory_id)
        FROM film LEFT JOIN inventory USING (film_id)
        WHERE store_id = 1
        GROUP BY film_id
        HAVING COUNT(inventory_id) < 3;
        
/* Consulta que prepara las películas con rating = PG/PG-13, INCLUIDAS LAS QUE TIENEN 0 COPIAS */
SELECT film_id, title, rating, COUNT(inventory_id) AS num_ejemplares FROM film LEFT JOIN inventory USING (film_id) WHERE rating LIKE 'PG%' GROUP BY film_id;

/* Dividido por tiendas */
SELECT film_id, title, rating, COUNT(inventory_id) AS num_ejemplares, store_id FROM film LEFT JOIN inventory USING (film_id) WHERE rating LIKE 'PG%' GROUP BY film_id, store_id;

/* RESULTADO */
WITH peliculas_con_3_copias_tienda_1 AS
	
    (SELECT COUNT(inventory_id)
	FROM film 
		LEFT JOIN inventory USING (film_id)
	WHERE store_id = 1
	GROUP BY film_id
	HAVING COUNT(inventory_id) < 3)
        
SELECT f.film_id, f.title, f.rating, COUNT(i.inventory_id) AS num_ejemplares
FROM film f
        LEFT JOIN inventory i ON (i.film_id = f.film_id)
WHERE rating = 

	(SELECT film_id, title, rating, COUNT(inventory_id) AS num_ejemplares FROM film LEFT JOIN inventory USING (film_id) WHERE rating LIKE 'PG%' GROUP BY film_id)
    
GROUP BY f.film_id
HAVING COUNT(i.inventory_id) < 3
ORDER BY COUNT(i.inventory_id) ASC, title ASC;