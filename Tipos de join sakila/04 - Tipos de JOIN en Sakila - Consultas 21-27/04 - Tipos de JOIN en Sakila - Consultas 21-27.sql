use sakila;
## CONSULTA 21 - Copias en la tienda 1

# Con LEFT JOIN, muestra las películas PG o PG-13 que tienen menos de tres copias en la tienda 1. 
# Incluye las que tienen cero copias en esa tienda, aunque tengan copias en la otra. 
# Columnas: film_id, title, rating, num_ejemplares. 
# Orden: Menor número de copias primero. En caso de empate, por título de A a Z.

/* TABLAS QUE NECESITO:
film -> inventory
 */

SELECT f.film_id, f.title, f.rating, COUNT(i.inventory_id) AS num_ejemplares
FROM film f
        LEFT JOIN inventory i ON (f.film_id = i.film_id AND i.store_id = 1)
        -- Filtro aquí el store_id dado que la condición es que las copias sean de la tienda 1 pero si
        -- alguna copia no es de la tienda 1, quiero descartarla pero manteniendo la película.
WHERE f.rating LIKE 'PG%'
-- Filtro aquí por rating dado que por lo que se filtran son propiedades de la película. Aquí es seguro 
-- filtrar por WHERE dado que estoy usando un LEFT JOIN y los atributos de la tabla principal (film), (Al usar LEFT JOIN la tengo que poner la primera para ello), por lo que en este 
-- caso no quita las filas con NULL y solo quita las filas que no cumplen el rating después del ON. Si 
-- llego a filtrar por una columna de inventory se quitarían los valores que no cumplan la condición (las filas con NULL), 
-- y aquí me interesa dejar hasta los que tienen 0, y filtrar aquí convertiría el LEFT JOIN en un INNER JOIN.
GROUP BY f.film_id
HAVING COUNT(i.inventory_id) < 3
-- Filtro aquí el COUNT(i.inventory_id) dado que el "COUNT()" siempre se ejecuta después de agrupar al ser una 
-- función de agregación, por lo que no se puede filtrar en un WHERE.
ORDER BY COUNT(i.inventory_id) ASC, title ASC;

## CONSULTA 22 - Películas sin copias en la tienda 2

# Con RIGHT JOIN, muestra las películas que duran al menos 120 minutos y tienen cero
# copias en la tienda 2, aunque tengan copias en la otra.
# Columnas: film_id, title, length, num_ejemplares.
# Orden: Por título de A a Z.

/* TABLAS QUE NECESITO:
film -> inventory
*/

SELECT f.film_id, f.title, f.length, COUNT(i.inventory_id) AS num_ejemplares
FROM inventory i
        RIGHT JOIN film f ON (f.film_id = i.film_id AND i.store_id = 2)
        -- Filtro aquí el store_id dado que la condición es que las copias sean de la tienda 2 pero si
        -- alguna copia no es de la tienda 2, quiero descartarla pero manteniendo la película.
WHERE f.length >= 120
-- Filtro aquí por duración dado que por lo que se filtran son propiedades de la película. Aquí es seguro 
-- filtrar por WHERE dado que estoy usando un RIGHT JOIN y los atributos de la tabla principal (film), (por eso tengo que colocarla en último lugar porque estoy usando RIGHT JOIN), por lo que en este 
-- caso no quita las filas con NULL y solo quita las filas que no cumplen la duración después del ON. Si 
-- llego a filtrar por una columna de inventory se quitarían los valores que no cumplan la condición (las filas con NULL), 
-- y aquí me interesa dejar hasta los que tienen 0, y filtrar aquí convertiría el RIGHT JOIN en un INNER JOIN.
GROUP BY f.film_id
HAVING COUNT(i.inventory_id) = 0
-- Filtro aquí el COUNT(i.inventory_id) dado que el "COUNT()" siempre se ejecuta después de agrupar al ser una 
-- función de agregación, por lo que no se puede filtrar en un WHERE.
ORDER BY f.title ASC;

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
        LEFT JOIN rental r ON (c.customer_id = r.customer_id AND r.rental_date >= '2005-05-01' AND r.rental_date < '2005-06-01')
        -- Filtro aquí el rental_date para que los alquileres fuera de mayo no cuenten y el cliente siga 
        -- apareciendo.
WHERE c.active = 1 AND c.store_id = 1
-- Filtro aquí por usuarios activos y store_id dado que por lo que se filtran son propiedades del cliente. Aquí es seguro 
-- filtrar por WHERE dado que estoy usando un LEFT JOIN y los atributos de la tabla principal (customer), (por eso, al usar LEFT JOIN, coloco la tabla a la izquierda como primera tabla), por lo que en este 
-- caso no quita las filas con NULL y solo quita las filas que no cumplen el active o la tienda asignada después del ON. Si 
-- llego a filtrar por una columna de rental se quitarían los valores que no cumplan la condición (las filas con NULL), 
-- y aquí me interesa dejar hasta los que tienen 0, y filtrar aquí convertiría el LEFT JOIN en un INNER JOIN.
GROUP BY c.customer_id
HAVING COUNT(r.rental_id) < 3
-- Filtro aquí el COUNT(r.rental_id) dado que el "COUNT()" siempre se ejecuta después de agrupar al ser una 
-- función de agregación, por lo que no se puede filtrar en un WHERE.
ORDER BY COUNT(r.rental_id) ASC, c.customer_id ASC;

-- --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- Regla GENERAL para recordar: 
-- En un LEFT JOIN, filtra la tabla izquierda en el WHERE y la derecha en el ON. 
-- En un RIGHT JOIN es al revés, porque la tabla que se conserva es la de la derecha.
-- --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- Regla MÁS PRECISA para recordar:
-- La regla general está bien, pero es mejor decir que la tabla que se conserva se filtra en el WHERE, la otra en el ON.
-- --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

## CONSULTA 24 - Pagos de clientes de la tienda 2

# Con RIGHT JOIN, muestra los clientes activos asignados a la tienda 2 con al menos cinco
# pagos individuales de importe igual o superior a 6,00. Cuenta y suma solo los pagos
# que cumplen ese importe mínimo.
# Columnas: customer_id, first_name, last_name, num_pagos, importe_total
# Orden: De más a menos pagos. Si empatan, por customer_id ascendente.

/* TABLAS QUE NECESITO:
customer -> payment
*/

SELECT c.customer_id, c.first_name, c.last_name, COUNT(p.payment_id) AS num_pagos, SUM(p.amount) AS importe_total
FROM payment p
        RIGHT JOIN customer c ON (c.customer_id = p.customer_id AND p.amount >= 6.00)
        -- Filtro aquí el amount para que los pagos menores que "6.00" no cuenten pero el cliente siga 
        -- apareciendo.
WHERE c.active = 1 AND c.store_id = 2
-- Filtro aquí por usuarios activos y store_id dado que por lo que se filtran son propiedades del cliente. Aquí es seguro 
-- filtrar por WHERE dado que estoy usando un RIGHT JOIN y los atributos de la tabla principal (customer), (es por eso que al usar RIGHT JOIN la coloco a la derecha, es decir, la última, para que sea la principal), por lo que en este 
-- caso no quita las filas con NULL y solo quita las filas que no cumplen el active o la tienda asignada después del ON. Si 
-- llego a filtrar por una columna de payment se quitarían los valores que no cumplan la condición (las filas con NULL), 
-- y aquí me interesa dejar hasta los que tienen 0, y filtrar aquí convertiría el RIGHT JOIN en un INNER JOIN.
GROUP BY c.customer_id
HAVING COUNT(p.payment_id) >= 5
-- Filtro aquí el COUNT(p.payment_id) dado que el "COUNT()" siempre se ejecuta después de agrupar al ser una 
-- función de agregación, por lo que no se puede filtrar en un WHERE.
ORDER BY COUNT(p.payment_id) DESC, c.customer_id ASC;

## CONSULTA 25 - Copias y alquileres en la tienda 1

# Con dos LEFT JOIN, muestra las películas PG-13 de al menos 90 minutos cuyas copias de
# la tienda 1 sumaron menos de cinco alquileres en mayo de 2005. Incluye las películas
# con cero alquileres, también si tienen cero copias en esa tienda. Cuenta cada copia de
# la tienda 1 una sola vez, se haya alquilado o no en mayo.
# Columnas: film_id, title, num_ejemplares, num_alquileres.
# Orden: Menor número de alquileres primero. En caso de empate, por título de A a Z.

/* TABLAS QUE NECESITO:
film -> inventory -> rental
*/

SELECT f.film_id, f.title, COUNT(DISTINCT i.inventory_id) AS num_ejemplares, COUNT(r.rental_id) AS num_alquileres
FROM film f
        LEFT JOIN inventory i ON (f.film_id = i.film_id AND i.store_id = 1)
        -- Filtro aquí el store_id dado que la condición es que las copias sean de la tienda 1 pero si
        -- alguna copia no es de la tienda 1, quiero descartarla pero manteniendo la película.
        LEFT JOIN rental r ON (i.inventory_id = r.inventory_id AND r.rental_date >= '2005-05-01' AND r.rental_date < '2005-06-01')
        -- Filtro aquí el rental_date para que los alquileres fuera de mayo no cuenten y la película siga 
        -- apareciendo.
WHERE f.rating = 'PG-13' AND f.length >= 90
-- Filtro aquí por rating y duración dado que por lo que se filtran son propiedades de la película. Aquí es seguro 
-- filtrar por WHERE dado que estoy usando un LEFT JOIN y los atributos de la tabla principal (film), (es por eso que al usar LEFT JOIN la coloco a la izquierda, es decir, la primera, para que sea la principal), por lo que en este 
-- caso no quita las filas con NULL y solo quita las filas que no cumplen el rating "PG-13" o la duración mínima después del ON. Si 
-- llego a filtrar por una columna de inventory o de rental se quitarían los valores que no cumplan la condición (las filas con NULL), 
-- y aquí me interesa dejar hasta los que tienen 0, y filtrar aquí convertiría el LEFT JOIN en un INNER JOIN.
GROUP BY f.film_id
HAVING COUNT(r.rental_id) < 5
-- Filtro aquí el COUNT(r.rental_id) dado que el "COUNT()" siempre se ejecuta después de agrupar al ser una 
-- función de agregación, por lo que no se puede filtrar en un WHERE.
ORDER BY COUNT(r.rental_id) ASC, title ASC;

## CONSULTA 26 - Actores en películas de clasificación R

# Con dos RIGHT JOIN, muestra los actores cuyo apellido empieza por B y que participaron
# en al menos cuatro películas de clasificación R. Cuenta únicamente sus películas de esa
# clasificación.
# Columnas: actor_id, first_name, last_name, num_peliculas_r.
# Orden: De más a menos películas. Si empatan, por actor_id ascendente.

/* TABLAS QUE NECESITO:
actor -> film_actor -> film
*/

SELECT a.actor_id, a.first_name, a.last_name, COUNT(f.film_id) AS num_peliculas_r
FROM film f
        RIGHT JOIN film_actor fa ON (f.film_id = fa.film_id AND f.rating = 'R')
        -- Filtro aquí el rating para que las que no cumplan el rating "R" no cuenten pero los actores sigan
        -- apareciendo.
        RIGHT JOIN actor a ON (fa.actor_id = a.actor_id)
WHERE a.last_name LIKE 'B%'
-- Filtro aquí por el apellido del actor dado que por lo que se filtran son propiedades del actor. Aquí es seguro 
-- filtrar por WHERE dado que no me piden incluir los actores que no empiecen por "B" y estoy usando un RIGHT JOIN con atributos de una tabla principal (actor), (es por eso que al usar RIGHT JOIN la coloco en la derecha del todo, es decir, la última), por lo que en este 
-- caso no quita las filas con NULL, pero quita las filas que no cumplen que el apellido empiece por "B" después del ON. Si 
-- llego a filtrar por una columna de film o de film_actor, se quitarían los valores que no cumplan la condición (las filas con NULL), además que filtrar aquí convertiría el RIGHT JOIN en un INNER JOIN.
GROUP BY a.actor_id
HAVING COUNT(f.film_id) >= 4
-- Filtro aquí el COUNT(f.film_id) dado que el "COUNT()" siempre se ejecuta después de agrupar al ser una 
-- función de agregación, por lo que no se puede filtrar en un WHERE.
ORDER BY COUNT(f.film_id) DESC, a.actor_id ASC;

## CONSULTA 27 - Alquileres y pagos de películas R en la tienda 2

# Usa tres LEFT JOIN para enlazar film,inventory,rental y payment.
# Muestra las películas de clasificación R que duran al menos 120 minutos y cuyas copias
# de la tienda 2 se alquilaron menos de tres veces en mayo de 2005. Incluye las películas
# con cero alquileres, incluso si no tienen copias en esa tienda.
# Cuenta cada alquiler una sola vez, con independencia de sus pagos. Para esos alquileres,
# cuenta y suma únicamente los pagos de importe igual o superior a 4,00. Si no hay pagos
# que cumplan ese mínimo, muestra cero en el recuento y en la suma.
# Columnas: film_id,title,num_alquileres,num_pagos,importe_total.
# Orden: De más a menos alquileres. Si empatan, por título de A a Z.

/* TABLAS QUE NECESITO:
film -> inventory -> rental -> payment
*/

SELECT f.film_id, f.title, COUNT(DISTINCT r.rental_id) AS num_alquileres, COUNT(p.payment_id) AS num_pagos, COALESCE(SUM(p.amount), 0) AS importe_total -- En lugar de "COALESCE(SUM(amount), 0)" puedo usar "IFNULL(SUM(amount), 0)". ES EQUIVALENTE.
FROM film f
        LEFT JOIN inventory i ON (f.film_id = i.film_id AND i.store_id = 2)
        -- Filtro aquí el store_id dado que la condición es que las copias sean de la tienda 2 pero si
        -- alguna copia no es de la tienda 2, quiero descartarla pero manteniendo la película.
        LEFT JOIN rental r ON (i.inventory_id = r.inventory_id AND r.rental_date >= '2005-05-01' AND r.rental_date < '2005-06-01')
        -- Filtro aquí el rental_date para que los alquileres fuera de mayo no cuenten y la película siga 
        -- apareciendo.
        LEFT JOIN payment p ON (r.rental_id = p.rental_id AND p.amount >= 4.00)
        -- Filtro aquí el precio mínimo dado que me interesa descartar los pagos que no cumplan el mínimo
        -- pero mantener los alquileres.
WHERE f.rating = 'R' AND f.length >= 120
-- Filtro aquí por rating y duración dado que por lo que se filtran son propiedades de la película. Aquí es seguro 
-- filtrar por WHERE dado que estoy usando un LEFT JOIN y los atributos de la tabla principal, por lo que en este 
-- caso no quita las filas con NULL y solo quita las filas que no cumplen el rating o la duración después del ON. Si 
-- llego a filtrar por una columna de rental o payment se quitarían los valores que no cumplan la condición (las filas con NULL), 
-- y aquí me interesa dejar hasta los que tienen 0, y filtrar aquí convertiría el LEFT JOIN en un INNER JOIN.
GROUP BY f.film_id
HAVING COUNT(DISTINCT r.rental_id) < 3
-- Filtro aquí el COUNT(DISTINCT rental_id) dado que el "COUNT()" siempre se ejecuta después de agrupar al ser una 
-- función de agregación, por lo que no se puede filtrar en un WHERE.
ORDER BY COUNT(DISTINCT r.rental_id) DESC, f.title ASC;