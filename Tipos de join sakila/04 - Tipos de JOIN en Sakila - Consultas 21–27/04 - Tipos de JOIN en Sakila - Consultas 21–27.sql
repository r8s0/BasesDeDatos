use sakila;
## CONSULTA 21 - Copias en la tienda 1

# Con LEFT JOIN, muestra las películas PG o PG-13 que tienen menos de tres copias en la tienda 1. 
# Incluye las que tienen cero copias en esa tienda, aunque tengan copias en la otra. 
# Columnas: film_id, title, rating, num_ejemplares. 
# Orden: Menor número de copias primero. En caso de empate, por título de A a Z.

/* TABLAS QUE NECESITO:
film -> inventory
 */

SELECT f.film_id, title, rating, COUNT(inventory_id) AS num_ejemplares
FROM film f
        LEFT JOIN inventory i ON (f.film_id = i.film_id AND store_id = 1)
WHERE rating LIKE 'PG%'
GROUP BY f.film_id
HAVING COUNT(inventory_id) < 3
ORDER BY COUNT(inventory_id) ASC, title ASC;

## CONSULTA 22 - Películas sin copias en la tienda 2

# Con RIGHT JOIN, muestra las películas que duran al menos 120 minutos y tienen cero
# copias en la tienda 2, aunque tengan copias en la otra.
# Columnas: film_id, title, length, num_ejemplares.
# Orden: Por título de A a Z.

/* TABLAS QUE NECESITO:
film -> inventory
*/

SELECT f.film_id, f.title, f.length, COUNT(inventory_id) AS num_ejemplares
FROM inventory i
        RIGHT JOIN film f ON (f.film_id = i.film_id AND i.store_id = 2)
WHERE length >= 120 
GROUP BY f.film_id
HAVING COUNT(inventory_id) = 0
ORDER BY title ASC;

## CONSULTA 23 - Clientes de la tienda 1 con pocos alquileres

# Con LEFT JOIN, muestra los clientes activos asignados a la tienda 1 que hicieron menos
# de tres alquileres en mayo de 2005.Incluye a quienes hicieron cero. Cuenta los alquileres
# del cliente sin filtrar por la tienda de la copia.
# Columnas: customer_id, first_name, last_name, num_alquileres.
# Orden: De menos a más alquileres. Si empatan, por customer_id ascendente.

/* TABLAS QUE NECESITO:
customer -> rental
*/

SELECT c.customer_id, c.first_name, c.last_name, COUNT(r.rental_id) AS num_alquileres
FROM customer c
        LEFT JOIN rental r ON (c.customer_id = r.customer_id AND rental_date >= '2005-05-01' AND rental_date < '2005-06-01')
WHERE c.active = 1 AND c.store_id = 1
GROUP BY c.customer_id
HAVING COUNT(r.rental_id) < 3
ORDER BY COUNT(r.rental_id) ASC, c.customer_id ASC;

-- Regla para recordar: 
-- En un LEFT JOIN, filtra la tabla izquierda en el WHERE y la derecha en el ON. 
-- En un RIGHT JOIN es al revés, porque la tabla que se conserva es la de la derecha.