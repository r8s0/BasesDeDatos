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

-- Con subconsulta en el WHERE.



-- Con WITH.
WITH num_alquileres_por_cliente AS 
	(SELECT customer_id, COUNT(rental_id) AS num_alquileres
	FROM rental
	GROUP BY customer_id)
SELECT num_alquileres, COUNT(customer_id) AS numero_clientes
FROM num_alquileres_por_cliente
GROUP BY num_alquileres
ORDER BY num_alquileres ASC;