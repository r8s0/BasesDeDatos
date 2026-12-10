use sakila;
# SUBCONSULTAS CON SAKILA

-- BLOQUE 1 DE SUBCONSULTAS

## Ejercicio 1:

/* Obtén las películas que pertenezcan al menos a una categoría con 65 o más películas
distintas en el catálogo, tengan o no copias y alquileres. Muestra film_id, title y length.
Cada película debe aparecer una sola vez, aunque pertenezca a varias categorías que
cumplan la condición. No cuentes películas sin categoría para decidir qué categorías
cumplen. Ordena por title y, en caso de empate, por film_id. */

-- 1) Categorías con más de 65 pelis distintas.

SELECT category_id
FROM film_category
GROUP BY category_id
HAVING COUNT(DISTINCT film_id) >= 65;

-- 2) Resultado.

SELECT film_id, title, length 
FROM film
		JOIN film_category USING(film_id)
WHERE category_id IN (SELECT category_id
					  FROM film_category
					  GROUP BY category_id
					  HAVING COUNT(DISTINCT film_id) >= 65)
ORDER BY title, film_id;

## Ejercicio 2:

/* Obtén el detalle de todos los pagos de los clientes cuyo importe total pagado sea estrictamente 
superior a 180. La suma incluye todos sus pagos, incluso los que no estén vinculados a un alquiler. 
Muestra payment_id, customer_id, payment_date y amount, con una fila por pago. Los clientes sin pagos 
no aportan filas. Ordena por customer_id, payment_date y payment_id. */

-- 1) Clientes manirrotos (gasta mucho dinero rápido).

SELECT customer_id
FROM payment
GROUP BY customer_id
HAVING SUM(amount) > 180;

-- Resultado. 

SELECT payment_id, customer_id, payment_date, amount
FROM payment
WHERE customer_id IN (SELECT customer_id
					  FROM payment
					  GROUP BY customer_id
					  HAVING SUM(amount) > 180)
ORDER BY customer_id, payment_date, payment_id;

## Ejercicio 3:

/* Construye la distribución de clientes según su número de alquileres: muestra
numero_alquileres y numero_clientes. Debe haber una fila por cada cantidad de alquileres 
que tenga al menos un cliente. Incluye a todos los clientes registrados, asignando
cero a quienes no tengan alquileres. Cada alquiler se cuenta una vez, esté devuelto o
pendiente. Ordena por numero_alquileres ascendente. */

-- Con subconsulta en el FROM.
SELECT num_alquileres, COUNT(customer_id) AS numero_clientes
FROM 
	(SELECT customer_id, COUNT(rental_id) AS num_alquileres
	FROM rental
	GROUP BY customer_id) AS num_alquileres_por_cliente
GROUP BY num_alquileres
ORDER BY num_alquileres ASC;

-- Con WITH.
WITH num_alquileres_por_cliente AS 
	(SELECT customer_id, COUNT(rental_id) AS num_alquileres
	FROM rental
	GROUP BY customer_id)
SELECT num_alquileres, COUNT(customer_id) AS numero_clientes
FROM num_alquileres_por_cliente
GROUP BY num_alquileres
ORDER BY num_alquileres ASC;

## Ejercicio 4:

/* Para cada tienda registrada, muestra store_id, total_pagado_clientes y numero_copias.
total_pagado_clientes es la suma de todos los pagos de los clientes asignados a esa
tienda mediante customer.store_id, aunque el alquiler corresponda a otra tienda o
payment.rental_id sea nulo.

numero_copias es el número de ejemplares físicos en el
inventario de esa tienda, contando cada inventory_id una sola vez, haya sido alquilado
o no. Incluye las tiendas sin clientes, sin pagos o sin inventario, con cero en la magnitud
correspondiente. Debe haber una fila por tienda, ordenada por store_id. */

-- Total pagado de los clientes
SELECT store_id, SUM(amount) AS total_pagado_clientes
FROM customer c 
	JOIN payment p ON c.customer_id = p.customer_id
GROUP BY c.store_id;

-- Número de copias
SELECT store_id, COUNT(DISTINCT inventory_id) AS numero_copias
FROM inventory
GROUP BY store_id;

-- Solución 1 (CON WITH)
WITH pagos AS (SELECT store_id, SUM(amount) AS total_pagado_clientes
			   FROM customer c 
					JOIN payment p ON c.customer_id = p.customer_id
			   GROUP BY c.store_id),
	copias AS (SELECT store_id, COUNT(DISTINCT inventory_id) AS numero_copias
			   FROM inventory
		       GROUP BY store_id)
SELECT *
FROM pagos
	JOIN copias USING (store_id);

-- Solución 2 (CON JOIN DE CONSULTAS)
SELECT *
FROM 	(SELECT store_id, SUM(amount) AS total_pagado_clientes
		 FROM customer c 
			  JOIN payment p ON c.customer_id = p.customer_id
		 GROUP BY c.store_id) AS pagos
	JOIN
		(SELECT store_id, COUNT(DISTINCT inventory_id) AS numero_copias
		 FROM inventory
		 GROUP BY store_id) AS copias
	USING (store_id);
    
-- Solución 3 (CON WITH - SOLUCIÓN DE VICTOR) (Hacer en casa)


## Ejercicio 5:

/* Obtén las películas cuya duración sea estrictamente superior a la duración media del
catálogo completo. Muestra film_id, title y length, una vez por película, incluyendo
las que no tengan inventario ni alquileres. Para calcular la media ignora las duraciones
nulas y exclúyelas también del resultado; si no hay ninguna duración conocida, no debe
aparecer ninguna película. Ordena por length descendente y film_id ascendente. */

SELECT AVG(length)
FROM film;

-- Solución (SUBCONSULTA EN WHERE)
SELECT film_id, title, length
FROM film
WHERE length > (SELECT AVG(length) FROM film)
ORDER BY length DESC, film_id ASC;

## Ejercicio 6:

/* Obtén los clientes cuyo importe total pagado sea estrictamente superior al importe
medio pagado por cliente registrado. Para esa referencia, reparte la suma de todos los
pagos entre todos los clientes registrados, incluidos los que no tienen pagos. Incluye en
las sumas los pagos sin alquiler asociado. Muestra customer_id, first_name, last_name y
total_pagado; asigna total cero a los clientes sin pagos. Si no hay clientes, el resultado
estará vacío. No redondees antes de comparar. Ordena por total_pagado descendente y
customer_id ascendente. */

-- Importe medio pagado
SELECT (SELECT SUM(amount) FROM payment) -- Incluye en las sumas los pagos sin alquiler asociado. 
			/ 
		(SELECT COUNT(customer_id) FROM customer); -- Incluye los que no tienen pagos. 

-- Solución
SELECT customer_id, first_name, last_name, SUM(amount) AS total_pagado
FROM customer JOIN payment USING (customer_id)
GROUP BY customer_id
HAVING SUM(amount) > ((SELECT SUM(amount) FROM payment) / (SELECT COUNT(customer_id) FROM customer))
ORDER BY total_pagado DESC, customer_id ASC;

## Ejercicio 7:

/* Obtén las películas cuyo replacement_cost sea estrictamente superior al coste medio de
reposición de las películas con su misma clasificación por edades (rating). La película
examinada participa también en su grupo de referencia. Incluye películas sin copias ni alquileres. Excluye del resultado las películas con rating o replacement_cost nulo; ignora los
costes nulos al calcular cada media. Muestra film_id, title, rating y replacement_cost,
una vez por película. Ordena por rating, replacement_cost descendente y film_id. */

-- Coste medio de reposición de las películas con su misma clasificación por edades (rating)
SELECT rating, AVG(replacement_cost)
FROM film
GROUP BY rating;

-- Solución
SELECT film_id, title, rating, replacement_cost
FROM film AS f_fuera
WHERE replacement_cost > (SELECT AVG(replacement_cost) 
						  FROM film AS f_dentro
						  WHERE f_fuera.rating = f_dentro.rating) -- Aquí hay que relacionar el film de fuera con el de dentro para comparar la película con la media de la categoría a la que pertenece.
ORDER BY rating, replacement_cost DESC, film_id;

-- Otra solución
WITH media_por_rating AS (SELECT rating, AVG(replacement_cost) AS media
						  FROM film
						  GROUP BY rating)
SELECT film_id, title, rating, replacement_cost
FROM film 
	JOIN media_por_rating USING (rating)
WHERE replacement_cost > media_por_rating.media
ORDER BY rating, replacement_cost DESC, film_id;

## Ejercicio 8:

/* Obtén los clientes cuyo importe total pagado sea estrictamente superior al total pagado por cada uno de los demás clientes asignados a su misma tienda mediante
customer.store_id. Cuenta todos los pagos del cliente, incluidos los que carezcan de
alquiler asociado, y asigna total cero a los clientes sin pagos. Si dos o más clientes empatan en el mayor total de una tienda, no muestres ninguno de ellos. Una tienda con un
único cliente lo selecciona, aunque no tenga pagos; una tienda sin clientes no aporta
filas. Muestra store_id, customer_id, first_name, last_name y total_pagado, una vez por
cliente, ordenados por store_id y customer_id. */

-- Total pagado por clientes
SELECT c.customer_id, first_name, last_name, COALESCE(SUM(amount), 0) AS total_pagado, c.store_id
FROM customer c 
	LEFT JOIN payment p USING (customer_id)
GROUP BY customer_id;

-- Solución (Comparación con otros clientes de su misma tienda)
SELECT c_fuera.store_id, c_fuera.customer_id, c_fuera.first_name, c_fuera.last_name, COALESCE(SUM(p_fuera.amount), 0) AS total_pagado
FROM customer c_fuera 
	LEFT JOIN payment p_fuera USING (customer_id)
GROUP BY customer_id
HAVING COALESCE(SUM(p_fuera.amount), 0) > ALL (SELECT COALESCE(SUM(p_dentro.amount), 0) -- Ver si hay alguna otra alternativa al ALL.
											   FROM customer c_dentro 
												   LEFT JOIN payment p_dentro USING (customer_id)
											   WHERE c_fuera.store_id = c_dentro.store_id AND c_fuera.customer_id != c_dentro.customer_id
											   GROUP BY customer_id)
ORDER BY c_fuera.store_id, c_fuera.customer_id;

-- Solución clase (Hacer en casa)
SELECT store_id, customer_id, first_name, last_name, SUM(amount)
FROM customer cfuera
	JOIN payment p USING (customer_id)
GROUP BY cfuera.customer_id
HAVING SUM(amount) > (SELECT )