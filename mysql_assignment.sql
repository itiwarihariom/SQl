-- 1) Create employees table with constraints
use company;

CREATE TABLE IF NOT EXISTS employees (
  emp_id INT NOT NULL,
  emp_name VARCHAR(100) NOT NULL,
  age INT NOT NULL CHECK (age >= 18),
  email VARCHAR(255) UNIQUE,
  salary DECIMAL(10,2) DEFAULT 30000.00,
  CONSTRAINT pk_employees PRIMARY KEY (emp_id)
);

-- 2) Purpose of constraints (short):
-- Ensure data integrity and business rules.
-- Common types: NOT NULL, UNIQUE, PRIMARY KEY, FOREIGN KEY, CHECK, DEFAULT.

-- 3) Why NOT NULL? Prevent missing required values.
-- Can a PK contain NULL? No. PRIMARY KEY implies NOT NULL + UNIQUE.

-- 4) Add/Remove constraints on existing table
-- Add:   ALTER TABLE employees ADD CONSTRAINT chk_age CHECK (age >= 18);
-- Drop:  ALTER TABLE employees DROP CHECK chk_age;       -- MySQL 8 named check
--        -- For other constraints: ALTER TABLE employees DROP INDEX email; (drops UNIQUE on email)
--        -- or ALTER TABLE employees DROP PRIMARY KEY; (then re-add if needed)

-- 5) Consequences of violations: statement fails with an error.
-- Example: INSERT INTO employees(emp_id, emp_name, age) VALUES (1,'A',16);
-- Error (MySQL): "ERROR 3819 (HY000): Check constraint 'chk_age' is violated."

-- 6) Products table: make product_id PK and price default 50.00
-- a) Primary key
ALTER TABLE products
  ADD CONSTRAINT pk_products PRIMARY KEY (product_id);
-- b) Default
ALTER TABLE products
  MODIFY price DECIMAL(10,2) DEFAULT 50.00;

-- 7) INNER JOIN students & classes
-- Tables: students(student_id, student_name, class_id), classes(class_id, class_name)
SELECT s.student_name, c.class_name
FROM students s
JOIN classes  c ON c.class_id = s.class_id;

-- 8) List all products even if not ordered (LEFT JOIN)
-- Tables: products, orders(order_id, customer_id), order_items(order_id, product_id)
-- Also show order_id & customer_name if present.
SELECT oi.order_id, cu.customer_name, p.product_name
FROM products p
LEFT JOIN order_items oi ON oi.product_id = p.product_id
LEFT JOIN orders o ON o.order_id   = oi.order_id
LEFT JOIN customers cu ON cu.customer_id = o.customer_id;

-- 9) Total sales amount for each product (INNER JOIN + SUM)
-- Assume order_items(quantity, unit_price)
SELECT p.product_id, p.product_name,
       SUM(oi.quantity * oi.unit_price) AS total_sales
FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name;

-- 10) order_id, customer_name, quantity ordered (3-table JOIN)
SELECT o.order_id, c.customer_name, SUM(oi.quantity) AS total_qty
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id, c.customer_name;

-- 1) Identify PKs & FKs (concept + examples)
-- Example PKs: actor.actor_id, film.film_id, customer.customer_id
-- Example FKs: film_actor(film_id -> film.film_id, actor_id -> actor.actor_id),
-- inventory(film_id -> film.film_id, store_id -> store.store_id)

use sakila;

-- 2) All details of actors
SELECT * FROM actor;

-- 3) All customer information
SELECT * FROM customer;
use world;
-- 4) Different countries
SELECT DISTINCT country_name FROM country;

-- 5) All active customers (active = 1)
SELECT * FROM customer WHERE active = 1;

-- 6) All rental IDs for customer with ID 1
SELECT rental_id FROM rental WHERE customer_id = 1;

-- 7) Films whose rental duration is > 5
SELECT film_id, title FROM film WHERE rental_duration > 5;

-- 8) Count of films with replacement_cost > 15 and < 20
SELECT COUNT(*) AS film_count
FROM film
WHERE replacement_cost > 15 AND replacement_cost < 20;

-- 9) Count of unique first names of actors
SELECT COUNT(DISTINCT first_name) AS unique_first_na4mes FROM actor;

-- 10) First 10 customer records
SELECT * FROM customer ORDER BY customer_id LIMIT 10;

-- 11) First 3 customers whose first_name starts with 'b'
SELECT * FROM customer
WHERE first_name LIKE 'b%'
ORDER BY customer_id
LIMIT 3;

-- 12) Names of first 5 movies rated 'G'
SELECT title FROM film
WHERE rating = 'G'
ORDER BY film_id
LIMIT 5;

-- 13) Customers whose first name starts with 'a'
SELECT * FROM customer WHERE first_name LIKE 'a%';

-- 14) Customers whose first name ends with 'a'
SELECT * FROM customer WHERE first_name LIKE '%a';

-- 15) First 4 cities that start and end with 'a'
SELECT city FROM city
WHERE city LIKE 'a%a'
ORDER BY city_id
LIMIT 4;

-- 16) Customers whose first name has 'NI' anywhere
SELECT * FROM customer WHERE first_name LIKE '%NI%';

-- 17) Customers whose first name has 'r' in 2nd position
SELECT * FROM customer WHERE first_name LIKE '_r%';

-- 18) First name starts with 'a' AND length >= 5
SELECT * FROM customer WHERE first_name LIKE 'a%' AND CHAR_LENGTH(first_name) >= 5;

-- 19) First name starts with 'a' and ends with 'o'
SELECT * FROM customer WHERE first_name LIKE 'a%o';

-- 20) Films with rating in ('PG','PG-13')
SELECT film_id, title FROM film WHERE rating IN ('PG','PG-13');

-- 21) Films with length between 50 and 100
SELECT film_id, title FROM film WHERE length BETWEEN 50 AND 100;

-- 22) Top 50 actors (by actor_id order)
SELECT * FROM actor ORDER BY actor_id LIMIT 50;

-- 23) Distinct film_ids from inventory
SELECT DISTINCT film_id FROM inventory;


--   FUNCTIONS

-- Q1) Total number of rentals
SELECT COUNT(*) AS total_rentals FROM rental;

-- Q2) Average rental duration (days)  -> difference between return_date and rental_date
SELECT AVG(DATEDIFF(return_date, rental_date)) AS avg_rental_days
FROM rental
WHERE return_date IS NOT NULL;

-- Q3) Customer names in uppercase
SELECT UPPER(first_name) AS first_name_upper, UPPER(last_name) AS last_name_upper
FROM customer;

-- Q4) Extract month from rental_date with rental_id
SELECT rental_id, MONTH(rental_date) AS rental_month
FROM rental;

-- GROUP BY
-- Q5) Count of rentals per customer
SELECT customer_id, COUNT(*) AS rentals_count
FROM rental
GROUP BY customer_id;

-- Q6) Total revenue by each store
SELECT s.store_id, SUM(p.amount) AS total_revenue
FROM payment p
JOIN staff   st ON st.staff_id = p.staff_id
JOIN store   s  ON s.store_id = st.store_id
GROUP BY s.store_id;

-- Q7) Total number of rentals per category
SELECT c.category_id, c.name AS category_name, COUNT(*) AS rentals
FROM category c
JOIN film_category fc ON fc.category_id = c.category_id
JOIN inventory i      ON i.film_id = fc.film_id
JOIN rental r         ON r.inventory_id = i.inventory_id
GROUP BY c.category_id, c.name;

-- Q8) Average rental rate per language
SELECT l.language_id, l.name AS language_name, AVG(f.rental_rate) AS avg_rental_rate
FROM language l
JOIN film f ON f.language_id = l.language_id
GROUP BY l.language_id, l.name;



--   JOINS
  

-- Q9) Movie title, customer's first and last name who rented it
SELECT f.title, c.first_name, c.last_name
FROM film f
JOIN inventory i ON i.film_id = f.film_id
JOIN rental r ON r.inventory_id = i.inventory_id
JOIN customer c ON c.customer_id = r.customer_id;

-- Q10) Names of all actors who appeared in "Gone with the Wind"
SELECT a.first_name, a.last_name
FROM actor a
JOIN film_actor fa ON fa.actor_id = a.actor_id
JOIN film f ON f.film_id = fa.film_id
WHERE f.title = 'Gone with the Wind';

-- Q11) Customer names with total amount they spent
SELECT c.customer_id, c.first_name, c.last_name, SUM(p.amount) AS total_spent
FROM customer c
JOIN payment p ON p.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name;

-- Q12) Titles of movies rented by each customer in a particular city (e.g., 'London')
SELECT ci.city, c.customer_id, c.first_name, c.last_name, GROUP_CONCAT(DISTINCT f.title ORDER BY f.title) AS titles
FROM customer c
JOIN address a  ON a.address_id = c.address_id
JOIN city ci ON ci.city_id = a.city_id
JOIN rental r ON r.customer_id = c.customer_id
JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN film f ON f.film_id = i.film_id
WHERE ci.city = 'London'
GROUP BY ci.city, c.customer_id, c.first_name, c.last_name;



--   ADVANCED JOINS & GROUP BY
 

-- Q13) Top 5 rented movies with counts
SELECT f.film_id, f.title, COUNT(*) AS times_rented
FROM film f
JOIN inventory i ON i.film_id = f.film_id
JOIN rental r ON r.inventory_id = i.inventory_id
GROUP BY f.film_id, f.title
ORDER BY times_rented DESC
LIMIT 5;

-- Q14) Customers who rented from both stores (1 and 2)
WITH cust_store AS (
  SELECT r.customer_id, s.store_id
  FROM rental r
  JOIN inventory i ON i.inventory_id = r.inventory_id
  JOIN store s ON s.store_id = i.store_id
  GROUP BY r.customer_id, s.store_id
)
SELECT c.customer_id, cu.first_name, cu.last_name
FROM (
  SELECT customer_id
  FROM cust_store
  GROUP BY customer_id
  HAVING SUM(store_id = 1) > 0 AND SUM(store_id = 2) > 0
) c
JOIN customer cu ON cu.customer_id = c.customer_id;


/* =====================
   WINDOW FUNCTIONS
   ===================== */

-- 1) Rank customers by total amount spent
WITH spend AS (
  SELECT customer_id, SUM(amount) AS total_spent
  FROM payment
  GROUP BY customer_id
)
SELECT customer_id, total_spent,
       RANK() OVER (ORDER BY total_spent DESC) AS spend_rank
FROM spend;

-- 2) Cumulative revenue by each film over time
-- (by payment date via rentals/inventory/film)
WITH film_pay AS (
  SELECT f.film_id, f.title, p.payment_date, p.amount
  FROM payment p
  JOIN rental r ON r.rental_id = p.rental_id
  JOIN inventory i ON i.inventory_id = r.inventory_id
  JOIN film f ON f.film_id = i.film_id
)
SELECT film_id, title, payment_date,
       SUM(amount) OVER (PARTITION BY film_id ORDER BY payment_date
                         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cum_revenue
FROM film_pay;

-- 3) Average rental duration for each film, considering films with similar lengths
SELECT f.film_id, f.title, f.length,
       AVG(DATEDIFF(r.return_date, r.rental_date))
         OVER (PARTITION BY f.length) AS avg_duration_by_length
FROM film f
JOIN inventory i ON i.film_id = f.film_id
JOIN rental r    ON r.inventory_id = i.inventory_id
WHERE r.return_date IS NOT NULL;

-- 4) Top 3 films in each category by rental counts
WITH cat_counts AS (
  SELECT c.category_id, c.name AS category_name, f.film_id, f.title, COUNT(*) AS rentals
  FROM category c
  JOIN film_category fc ON fc.category_id = c.category_id
  JOIN film f ON f.film_id = fc.film_id
  JOIN inventory i ON i.film_id = f.film_id
  JOIN rental r ON r.inventory_id = i.inventory_id
  GROUP BY c.category_id, c.name, f.film_id, f.title
)
SELECT * FROM (
  SELECT category_id, category_name, film_id, title, rentals,
         ROW_NUMBER() OVER (PARTITION BY category_id ORDER BY rentals DESC) AS rn
  FROM cat_counts
) t
WHERE rn <= 3;

-- 5) Difference in rental counts between customer's total and average across all customers
WITH cust_rentals AS (
  SELECT customer_id, COUNT(*) AS rentals
  FROM rental
  GROUP BY customer_id
),
avg_r AS (
  SELECT AVG(rentals) AS avg_rentals FROM cust_rentals
)
SELECT c.customer_id, c.rentals,
       (c.rentals - a.avg_rentals) AS diff_from_avg
FROM cust_rentals c CROSS JOIN avg_r a;

-- 6) Monthly revenue trend (entire store)
SELECT DATE_FORMAT(payment_date, '%Y-%m') AS ym,
       SUM(amount) AS monthly_revenue
FROM payment
GROUP BY ym
ORDER BY ym;

-- 7) Customers in the top 20% by total spending
WITH spend AS (
  SELECT customer_id, SUM(amount) AS total_spent
  FROM payment
  GROUP BY customer_id
),
ranked AS (
  SELECT customer_id, total_spent,
         PERCENT_RANK() OVER (ORDER BY total_spent) AS pr
  FROM spend
)
SELECT customer_id, total_spent
FROM ranked
WHERE pr >= 0.80;

-- 8) Running total of rentals per category ordered by rental count
WITH cat_counts AS (
  SELECT c.category_id, c.name AS category_name, COUNT(*) AS rentals
  FROM category c
  JOIN film_category fc ON fc.category_id = c.category_id
  JOIN inventory i ON i.film_id = fc.film_id
  JOIN rental r ON r.inventory_id = i.inventory_id
  GROUP BY c.category_id, c.name
)
SELECT category_id, category_name, rentals,
       SUM(rentals) OVER (ORDER BY rentals) AS running_total
FROM cat_counts
ORDER BY rentals;

-- 9) Films rented less than the average count in their category
WITH cat_film_counts AS (
  SELECT c.category_id, f.film_id, COUNT(*) AS cnt
  FROM category c
  JOIN film_category fc ON fc.category_id = c.category_id
  JOIN inventory i ON i.film_id = fc.film_id
  JOIN rental r ON r.inventory_id = i.inventory_id
  JOIN film f ON f.film_id = i.film_id
  GROUP BY c.category_id, f.film_id
),
cat_avg AS (
  SELECT category_id, AVG(cnt) AS avg_cnt
  FROM cat_film_counts
  GROUP BY category_id
)
SELECT f.film_id, f.title, c.name AS category_name, x.cnt
FROM cat_film_counts x
JOIN cat_avg a ON a.category_id = x.category_id
JOIN film f ON f.film_id = x.film_id
JOIN film_category fc ON fc.film_id = f.film_id AND fc.category_id = x.category_id
JOIN category c ON c.category_id = x.category_id
WHERE x.cnt < a.avg_cnt;

-- 10) Top 5 months by revenue
WITH monthly AS (
  SELECT DATE_FORMAT(payment_date, '%Y-%m') AS ym, SUM(amount) AS rev
  FROM payment
  GROUP BY ym
)
SELECT ym, rev
FROM monthly
ORDER BY rev DESC
LIMIT 5;



--   NORMALIZATION & CTE (Short Explanations + SQL)
 

-- 1NF: Each cell atomic, no repeating groups.
-- Example (concept): If a table "customer_phones(customer_id, phones)" stores comma-separated phones,
-- normalize to customer_phone(customer_id, phone).

-- 2NF: In a table with composite PK, every non-key attribute must depend on the whole key.
-- Example: If table order_item(order_id, product_id, product_name) -> product_name depends only on product_id,
-- move product_name to product table.

-- 3NF: No transitive dependencies: non-key -> non-key.
-- Example: customer(address_id -> city) inside customer table: move city to address table (already done in Sakila).

-- Normalization process: Start from unnormalized -> 1NF (atomic attributes, new rows for repeats),
-- -> 2NF (remove partial dependencies), -> 3NF (remove transitive deps).

-- CTE Basics: distinct actor names and number of films
WITH actor_counts AS (
  SELECT a.actor_id, CONCAT(a.first_name,' ',a.last_name) AS actor_name,
         COUNT(fa.film_id) AS films_count
  FROM actor a
  LEFT JOIN film_actor fa ON fa.actor_id = a.actor_id
  GROUP BY a.actor_id, actor_name
)
SELECT actor_name, films_count FROM actor_counts;

-- CTE with Joins: film title, language, rental rate
WITH film_lang AS (
  SELECT f.film_id, f.title, l.name AS language_name, f.rental_rate
  FROM film f
  JOIN language l ON l.language_id = f.language_id
)
SELECT * FROM film_lang;

-- CTE for Aggregation: total revenue by each customer
WITH customer_revenue AS (
  SELECT customer_id, SUM(amount) AS total_revenue
  FROM payment
  GROUP BY customer_id
)
SELECT * FROM customer_revenue ORDER BY total_revenue DESC;

-- CTE with Window Function: rank films by rental duration
WITH film_rank AS (
  SELECT film_id, title, rental_duration,
         RANK() OVER (ORDER BY rental_duration DESC) AS rnk
  FROM film
)
SELECT * FROM film_rank;

-- CTE & Filtering: customers with > 2 rentals + join for details
WITH rental_counts AS (
  SELECT customer_id, COUNT(*) AS cnt
  FROM rental
  GROUP BY customer_id
  HAVING cnt > 2
)
SELECT rc.customer_id, c.first_name, c.last_name, rc.cnt
FROM rental_counts rc
JOIN customer c ON c.customer_id = rc.customer_id;

-- CTE Date Calculations: rentals per month
WITH monthly_rentals AS (
  SELECT DATE_FORMAT(rental_date, '%Y-%m') AS ym, COUNT(*) AS cnt
  FROM rental
  GROUP BY ym
)
SELECT * FROM monthly_rentals ORDER BY ym;

-- CTE Self-Join: pairs of actors who appeared together
WITH pairs AS (
  SELECT fa1.actor_id AS actor_a, fa2.actor_id AS actor_b, fa1.film_id
  FROM film_actor fa1
  JOIN film_actor fa2 ON fa2.film_id = fa1.film_id AND fa2.actor_id > fa1.actor_id
)
SELECT a.first_name AS a_fn, a.last_name AS a_ln,
       b.first_name AS b_fn, b.last_name AS b_ln,
       p.film_id
FROM pairs p
JOIN actor a ON a.actor_id = p.actor_a
JOIN actor b ON b.actor_id = p.actor_b;

-- Recursive CTE: employees who report to a manager (staff.reports_to)
WITH RECURSIVE staff_tree AS (
  SELECT staff_id, first_name, last_name, reports_to, 0 AS level
  FROM staff
  WHERE staff_id = @manager_id    -- set this variable before running

  UNION ALL

  SELECT s.staff_id, s.first_name, s.last_name, s.reports_to, st.level + 1
  FROM staff s
  JOIN staff_tree st ON s.reports_to = st.staff_id
)
SELECT * FROM staff_tree ORDER BY level, staff_id;
