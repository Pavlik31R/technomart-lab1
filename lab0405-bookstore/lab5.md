# Звіт з лабораторної роботи 5

## Результати аналізу продуктивності

### запити до 
### Запит 1 Топ-10 покупців за сумою покупок (з JOIN по orders і customers)
EXPLAIN ANALYZE
bookstore-# SELECT 
bookstore-#     c.customer_id,
bookstore-#     c.first_name || ' ' || c.last_name AS full_name,
bookstore-#     c.email,
bookstore-#     COUNT(o.order_id) AS orders_count,
bookstore-#     COALESCE(SUM(o.total_amount), 0) AS total_spent
bookstore-# FROM customers c
bookstore-# LEFT JOIN orders o ON c.customer_id = o.customer_id
bookstore-# WHERE o.status = 'completed' OR o.status IS NULL
bookstore-# GROUP BY c.customer_id, c.first_name, c.last_name, c.email
bookstore-# HAVING COALESCE(SUM(o.total_amount), 0) > 0
bookstore-# ORDER BY total_spent DESC
bookstore-# LIMIT 10;
                                                                  QUERY PLAN                                                                   
-----------------------------------------------------------------------------------------------------------------------------------------------
 Limit  (cost=31.97..31.98 rows=2 width=530) (actual time=0.308..0.368 rows=10 loops=1)
   ->  Sort  (cost=31.97..31.98 rows=2 width=530) (actual time=0.304..0.336 rows=10 loops=1)
         Sort Key: (COALESCE(sum(o.total_amount), '0'::numeric)) DESC
         Sort Method: quicksort  Memory: 26kB
         ->  GroupAggregate  (cost=31.78..31.96 rows=2 width=530) (actual time=0.200..0.272 rows=12 loops=1)
               Group Key: c.customer_id
               Filter: (COALESCE(sum(o.total_amount), '0'::numeric) > '0'::numeric)
               ->  Sort  (cost=31.78..31.79 rows=7 width=478) (actual time=0.176..0.208 rows=14 loops=1)
                     Sort Key: c.customer_id
                     Sort Method: quicksort  Memory: 26kB
                     ->  Hash Right Join  (cost=12.93..31.68 rows=7 width=478) (actual time=0.074..0.148 rows=14 loops=1)
                           Hash Cond: (o.customer_id = c.customer_id)
                           Filter: (((o.status)::text = 'completed'::text) OR (o.status IS NULL))
                           ->  Seq Scan on orders o  (cost=0.00..16.90 rows=690 width=82) (actual time=0.004..0.026 rows=14 loops=1)
                           ->  Hash  (cost=11.30..11.30 rows=130 width=458) (actual time=0.051..0.055 rows=12 loops=1)
                                 Buckets: 1024  Batches: 1  Memory Usage: 10kB
                                 ->  Seq Scan on customers c  (cost=0.00..11.30 rows=130 width=458) (actual time=0.007..0.025 rows=12 loops=1)
 Planning Time: 0.787 ms
 Execution Time: 0.442 ms
(19 rows)


### Запит 2 Книги, видані після 2020 року, з категоріями та авторами, відсортовані за ціною
EXPLAIN ANALYZE
bookstore-# SELECT 
bookstore-#     b.title,
bookstore-#     a.first_name || ' ' || a.last_name AS author,
bookstore-#     c.name AS category,
bookstore-#     p.name AS publisher,
bookstore-#     b.price,
bookstore-#     b.publication_year
bookstore-# FROM books b
bookstore-# JOIN authors a ON b.author_id = a.author_id
bookstore-# JOIN categories c ON b.category_id = c.category_id
bookstore-# JOIN publishers p ON b.publisher_id = p.publisher_id
bookstore-# WHERE b.publication_year > 2020
bookstore-# ORDER BY b.price DESC;
                                                                  QUERY PLAN                                                                   
-----------------------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=57.60..57.72 rows=47 width=806) (actual time=0.094..0.128 rows=0 loops=1)
   Sort Key: b.price DESC
   Sort Method: quicksort  Memory: 25kB
   ->  Hash Join  (cost=39.81..56.30 rows=47 width=806) (actual time=0.078..0.109 rows=0 loops=1)
         Hash Cond: (c.category_id = b.category_id)
         ->  Seq Scan on categories c  (cost=0.00..14.20 rows=420 width=122) (actual time=0.006..0.008 rows=1 loops=1)
         ->  Hash  (cost=39.23..39.23 rows=47 width=896) (actual time=0.056..0.081 rows=0 loops=1)
               Buckets: 1024  Batches: 1  Memory Usage: 8kB
               ->  Hash Join  (cost=25.87..39.23 rows=47 width=896) (actual time=0.053..0.074 rows=0 loops=1)
                     Hash Cond: (p.publisher_id = b.publisher_id)
                     ->  Seq Scan on publishers p  (cost=0.00..12.10 rows=210 width=222) (actual time=0.003..0.005 rows=1 loops=1)
                     ->  Hash  (cost=25.28..25.28 rows=47 width=682) (actual time=0.038..0.053 rows=0 loops=1)
                           Buckets: 1024  Batches: 1  Memory Usage: 8kB
                           ->  Hash Join  (cost=12.34..25.28 rows=47 width=682) (actual time=0.036..0.047 rows=0 loops=1)
                                 Hash Cond: (a.author_id = b.author_id)
                                 ->  Seq Scan on authors a  (cost=0.00..11.80 rows=180 width=240) (actual time=0.012..0.014 rows=1 loops=1)
                                 ->  Hash  (cost=11.75..11.75 rows=47 width=450) (actual time=0.011..0.016 rows=0 loops=1)
                                       Buckets: 1024  Batches: 1  Memory Usage: 8kB
                                       ->  Seq Scan on books b  (cost=0.00..11.75 rows=47 width=450) (actual time=0.008..0.009 rows=0 loops=1)
                                             Filter: (publication_year > 2020)
                                             Rows Removed by Filter: 15
 Planning Time: 1.498 ms
 Execution Time: 0.198 ms
(23 rows)



### Запит 3 Деталі замовлень за останні 30 днів з назвами книг
bookstore=# EXPLAIN ANALYZE
bookstore-# SELECT 
bookstore-#     o.order_id,
bookstore-#     o.order_date,
bookstore-#     c.email,
bookstore-#     b.title,
bookstore-#     oi.quantity,
bookstore-#     oi.quantity * b.price AS item_total
bookstore-# FROM orders o
bookstore-# JOIN customers c ON o.customer_id = c.customer_id
bookstore-# JOIN order_items oi ON o.order_id = oi.order_id
bookstore-# JOIN books b ON oi.book_id = b.book_id
bookstore-# WHERE o.order_date > CURRENT_DATE - INTERVAL '30 days'
bookstore-#   AND o.status IN ('processing', 'completed')
bookstore-# ORDER BY o.order_date DESC;
                                                                       QUERY PLAN                                                                       
--------------------------------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=60.67..60.68 rows=4 width=684) (actual time=0.083..0.106 rows=0 loops=1)
   Sort Key: o.order_date DESC
   Sort Method: quicksort  Memory: 25kB
   ->  Nested Loop  (cost=24.86..60.63 rows=4 width=684) (actual time=0.045..0.064 rows=0 loops=1)
         ->  Nested Loop  (cost=24.71..59.82 rows=4 width=238) (actual time=0.042..0.058 rows=0 loops=1)
               ->  Hash Join  (cost=20.51..32.30 rows=2 width=230) (actual time=0.039..0.052 rows=0 loops=1)
                     Hash Cond: (c.customer_id = o.customer_id)
                     ->  Seq Scan on customers c  (cost=0.00..11.30 rows=130 width=222) (actual time=0.005..0.007 rows=1 loops=1)
                     ->  Hash  (cost=20.48..20.48 rows=2 width=16) (actual time=0.026..0.033 rows=0 loops=1)
                           Buckets: 1024  Batches: 1  Memory Usage: 8kB
                           ->  Bitmap Heap Scan on orders o  (cost=5.88..20.48 rows=2 width=16) (actual time=0.023..0.028 rows=0 loops=1)
                                 Recheck Cond: (order_date > (CURRENT_DATE - '30 days'::interval))
                                 Filter: ((status)::text = ANY ('{processing,completed}'::text[]))
                                 Heap Blocks: exact=1
                                 ->  Bitmap Index Scan on idx_orders_date  (cost=0.00..5.88 rows=230 width=0) (actual time=0.018..0.019 rows=1 loops=1)
                                       Index Cond: (order_date > (CURRENT_DATE - '30 days'::interval))
               ->  Bitmap Heap Scan on order_items oi  (cost=4.21..13.69 rows=7 width=12) (never executed)
                     Recheck Cond: (order_id = o.order_id)
                     ->  Bitmap Index Scan on idx_order_items_order_id  (cost=0.00..4.21 rows=7 width=0) (never executed)
                           Index Cond: (order_id = o.order_id)
         ->  Index Scan using books_pkey on books b  (cost=0.14..0.20 rows=1 width=438) (never executed)
               Index Cond: (book_id = oi.book_id)
 Planning Time: 0.769 ms
 Execution Time: 0.196 ms
(24 rows)

### запити після 

Запит 1
bookstore=# EXPLAIN ANALYZE
bookstore-# SELECT 
bookstore-#     c.customer_id,
bookstore-#     c.first_name || ' ' || c.last_name AS full_name,
bookstore-#     c.email,
bookstore-#     COUNT(o.order_id) AS orders_count,
bookstore-#     COALESCE(SUM(o.total_amount), 0) AS total_spent
bookstore-# FROM customers c
bookstore-# LEFT JOIN orders o ON c.customer_id = o.customer_id
bookstore-# WHERE o.status = 'completed' OR o.status IS NULL
bookstore-# GROUP BY c.customer_id, c.first_name, c.last_name, c.email
bookstore-# HAVING COALESCE(SUM(o.total_amount), 0) > 0
bookstore-# ORDER BY total_spent DESC
bookstore-# LIMIT 10;
                                                            QUERY PLAN                                                             
-----------------------------------------------------------------------------------------------------------------------------------
 Limit  (cost=13.54..13.55 rows=3 width=530) (actual time=0.268..0.334 rows=10 loops=1)
   ->  Sort  (cost=13.54..13.55 rows=3 width=530) (actual time=0.264..0.296 rows=10 loops=1)
         Sort Key: (COALESCE(sum(o.total_amount), '0'::numeric)) DESC
         Sort Method: quicksort  Memory: 26kB
         ->  HashAggregate  (cost=13.35..13.52 rows=3 width=530) (actual time=0.204..0.242 rows=12 loops=1)
               Group Key: c.customer_id
               Filter: (COALESCE(sum(o.total_amount), '0'::numeric) > '0'::numeric)
               Batches: 1  Memory Usage: 24kB
               ->  Hash Left Join  (cost=1.32..13.28 rows=10 width=478) (actual time=0.089..0.176 rows=14 loops=1)
                     Hash Cond: (c.customer_id = o.customer_id)
                     Filter: (((o.status)::text = 'completed'::text) OR (o.status IS NULL))
                     ->  Seq Scan on customers c  (cost=0.00..11.30 rows=130 width=458) (actual time=0.007..0.027 rows=12 loops=1)
                     ->  Hash  (cost=1.14..1.14 rows=14 width=82) (actual time=0.067..0.072 rows=14 loops=1)
                           Buckets: 1024  Batches: 1  Memory Usage: 9kB
                           ->  Seq Scan on orders o  (cost=0.00..1.14 rows=14 width=82) (actual time=0.006..0.032 rows=14 loops=1)
 Planning Time: 0.527 ms
 Execution Time: 0.426 ms
(17 rows)


Запит 2
bookstore=# EXPLAIN ANALYZE
bookstore-# SELECT 
bookstore-#     b.title,
bookstore-#     a.first_name || ' ' || a.last_name AS author,
bookstore-#     c.name AS category,
bookstore-#     p.name AS publisher,
bookstore-#     b.price,
bookstore-#     b.publication_year
bookstore-# FROM books b
bookstore-# JOIN authors a ON b.author_id = a.author_id
bookstore-# JOIN categories c ON b.category_id = c.category_id
bookstore-# JOIN publishers p ON b.publisher_id = p.publisher_id
bookstore-# WHERE b.publication_year > 2020
bookstore-# ORDER BY b.price DESC;
                                                                 QUERY PLAN                                                                  
---------------------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=42.75..42.76 rows=5 width=806) (actual time=0.074..0.106 rows=0 loops=1)
   Sort Key: b.price DESC
   Sort Method: quicksort  Memory: 25kB
   ->  Hash Join  (cost=26.84..42.69 rows=5 width=806) (actual time=0.058..0.088 rows=0 loops=1)
         Hash Cond: (c.category_id = b.category_id)
         ->  Seq Scan on categories c  (cost=0.00..14.20 rows=420 width=122) (actual time=0.006..0.008 rows=1 loops=1)
         ->  Hash  (cost=26.77..26.77 rows=5 width=896) (actual time=0.045..0.069 rows=0 loops=1)
               Buckets: 1024  Batches: 1  Memory Usage: 8kB
               ->  Hash Join  (cost=13.84..26.77 rows=5 width=896) (actual time=0.043..0.063 rows=0 loops=1)
                     Hash Cond: (p.publisher_id = b.publisher_id)
                     ->  Seq Scan on publishers p  (cost=0.00..12.10 rows=210 width=222) (actual time=0.004..0.006 rows=1 loops=1)
                     ->  Hash  (cost=13.78..13.78 rows=5 width=682) (actual time=0.032..0.047 rows=0 loops=1)
                           Buckets: 1024  Batches: 1  Memory Usage: 8kB
                           ->  Hash Join  (cost=1.25..13.78 rows=5 width=682) (actual time=0.028..0.040 rows=0 loops=1)
                                 Hash Cond: (a.author_id = b.author_id)
                                 ->  Seq Scan on authors a  (cost=0.00..11.80 rows=180 width=240) (actual time=0.003..0.004 rows=1 loops=1)
                                 ->  Hash  (cost=1.19..1.19 rows=5 width=450) (actual time=0.012..0.017 rows=0 loops=1)
                                       Buckets: 1024  Batches: 1  Memory Usage: 8kB
                                       ->  Seq Scan on books b  (cost=0.00..1.19 rows=5 width=450) (actual time=0.009..0.011 rows=0 loops=1)
                                             Filter: (publication_year > 2020)
                                             Rows Removed by Filter: 15
 Planning Time: 0.476 ms
 Execution Time: 0.191 ms
(23 rows)



Запит 3 
bookstore=# EXPLAIN ANALYZE
bookstore-# SELECT 
bookstore-#     o.order_id,
bookstore-#     o.order_date,
bookstore-#     c.email,
bookstore-#     b.title,
bookstore-#     oi.quantity,
bookstore-#     oi.quantity * b.price AS item_total
bookstore-# FROM orders o
bookstore-# JOIN customers c ON o.customer_id = c.customer_id
bookstore-# JOIN order_items oi ON o.order_id = oi.order_id
bookstore-# JOIN books b ON oi.book_id = b.book_id
bookstore-# WHERE o.order_date > CURRENT_DATE - INTERVAL '30 days'
bookstore-#   AND o.status IN ('processing', 'completed')
bookstore-# ORDER BY o.order_date DESC;
                                                                      QUERY PLAN                                                                       
-------------------------------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=29.26..29.51 rows=97 width=684) (actual time=0.132..0.155 rows=0 loops=1)
   Sort Key: o.order_date DESC
   Sort Method: quicksort  Memory: 25kB
   ->  Hash Join  (cost=5.69..26.06 rows=97 width=684) (actual time=0.112..0.131 rows=0 loops=1)
         Hash Cond: (oi.book_id = b.book_id)
         ->  Nested Loop  (cost=4.35..23.99 rows=97 width=238) (actual time=0.018..0.027 rows=0 loops=1)
               ->  Nested Loop  (cost=0.14..9.56 rows=1 width=230) (actual time=0.015..0.020 rows=0 loops=1)
                     ->  Seq Scan on orders o  (cost=0.00..1.28 rows=1 width=16) (actual time=0.012..0.014 rows=0 loops=1)
                           Filter: (((status)::text = ANY ('{processing,completed}'::text[])) AND (order_date > (CURRENT_DATE - '30 days'::interval)))
                           Rows Removed by Filter: 14
                     ->  Index Scan using customers_pkey on customers c  (cost=0.14..8.16 rows=1 width=222) (never executed)
                           Index Cond: (customer_id = o.customer_id)
               ->  Bitmap Heap Scan on order_items oi  (cost=4.21..14.35 rows=7 width=12) (never executed)
                     Recheck Cond: (order_id = o.order_id)
                     ->  Bitmap Index Scan on idx_order_items_order_id  (cost=0.00..4.21 rows=7 width=0) (never executed)
                           Index Cond: (order_id = o.order_id)
         ->  Hash  (cost=1.15..1.15 rows=15 width=438) (actual time=0.086..0.092 rows=15 loops=1)
               Buckets: 1024  Batches: 1  Memory Usage: 10kB
               ->  Seq Scan on books b  (cost=0.00..1.15 rows=15 width=438) (actual time=0.014..0.044 rows=15 loops=1)
 Planning Time: 0.426 ms
 Execution Time: 0.269 ms
(21 rows)




## Опис створених індексів
Індекс 1: Для агрегування по статусу замовлень  
--CREATE INDEX idx_orders_status ON orders(status);

Індекс 2: Складений індекс для Запиту 3 (order_date + status) 
--CREATE INDEX idx_orders_date_status ON orders(order_date DESC, status); 

Індекс 3: Для сортування книг за ціною (часто використовується в магазині) 
--CREATE INDEX idx_books_price ON books(price DESC);


## SQL код представлень та тригерів
--Представлення 1: Топ-книги за ціною
CREATE VIEW top_expensive_books AS
SELECT 
    b.book_id,
    b.title,
    a.first_name || ' ' || a.last_name AS author,
    b.price,
    p.name AS publisher
FROM books b
JOIN authors a ON b.author_id = a.author_id
JOIN publishers p ON b.publisher_id = p.publisher_id
ORDER BY b.price DESC
LIMIT 20;

--Представлення 2 Статистика покупців
CREATE VIEW customer_statistics AS
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS full_name,
    c.email,
    COUNT(o.order_id) AS total_orders,
    COALESCE(SUM(o.total_amount), 0) AS total_spent,
    MAX(o.order_date) AS last_order_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.status = 'completed' OR o.status IS NULL
GROUP BY c.customer_id, c.first_name, c.last_name, c.email;

--Перевірка:
bookstore=# SELECT * FROM top_expensive_books LIMIT 5;
 book_id |               title                |         author         | price  |   publisher    
---------+------------------------------------+------------------------+--------+----------------
      10 | Ім'я рози                          | Умберто Еко            | 520.00 | Vintage
      14 | Гаррі Поттер і таємна кімната      | Джоан Роулінг          | 500.00 | Bloomsbury
      13 | Гаррі Поттер і філософський камінь | Джоан Роулінг          | 480.00 | Bloomsbury
       9 | Сто років самотності               | Габріель Гарсія Маркес | 480.00 | Vintage
      11 | Kafka on the Shore                 | Харукі Муракамі        | 450.00 | Harvill Secker
(5 rows)

bookstore=# SELECT * FROM customer_statistics ORDER BY total_spent DESC LIMIT 10;
 customer_id |     full_name      |         email          | total_orders | total_spent |   last_order_date   
-------------+--------------------+------------------------+--------------+-------------+---------------------
           3 | Андрій Іваненко    | a.ivanenko@email.com   |            2 |     2040.00 | 2024-11-18 12:30:00
           9 | Сергій Ткаченко    | s.tkachenko@email.com  |            1 |     1400.00 | 2024-11-22 09:30:00
          12 | Ірина Павленко     | i.pavlenko@email.com   |            1 |     1280.00 | 2024-12-01 13:20:00
           1 | Олександр Петренко | o.petrenko@email.com   |            2 |     1250.00 | 2024-11-15 10:00:00
           7 | Ігор Бондаренко    | i.bondarenko@email.com |            1 |     1100.00 | 2024-11-12 15:45:00
          10 | Юлія Романенко     | y.romanenko@email.com  |            1 |      950.00 | 2024-11-25 16:15:00
           5 | Дмитро Мельник     | d.melnyk@email.com     |            1 |      900.00 | 2024-11-08 11:00:00
           8 | Тетяна Кравченко   | t.kravchenko@email.com |            1 |      800.00 | 2024-11-20 14:00:00
          11 | Василь Гриценко    | v.hrytsenko@email.com  |            1 |      720.00 | 2024-11-28 11:45:00
           6 | Олена Шевченко     | o.shevchenko@email.com |            1 |      520.00 | 2024-11-10 13:30:00
(10 rows)


## Система прав доступу
--1 Створення користувача з обмеженими правами

CREATE USER test WITH PASSWORD '1234';

-- 2. Надаємо дозвіл на підключення до бази даних
GRANT CONNECT ON DATABASE bookstore TO test;

-- 3. Надаємо дозвіл на використання (доступ до структури) схеми public
GRANT USAGE ON SCHEMA public TO test;

-- 4. Тільки читання (SELECT) на КОНКРЕТНІ таблиці
GRANT SELECT ON customers, books, orders, authors, categories, publishers TO test;

-- 5. Доступ тільки для читання (SELECT) до представлень
GRANT SELECT ON top_expensive_books, customer_statistics TO test;

### тест 
 ❯ docker exec -it bookstore_db psql -U test  -d bookstore
psql (15.15)
Type "help" for help.

bookstore=> SELECT * FROM books LIMIT 5;    --- має працювати і працює 
 book_id |        title         |     isbn      | publication_year | pages | price  |               description               | author_id | publisher_id | category_id |         created_at         
---------+----------------------+---------------+------------------+-------+--------+-----------------------------------------+-----------+--------------+-------------+----------------------------
       1 | Кобзар               | 9786175850312 |             1840 |   450 | 350.00 | Збірка поетичних творів Тараса Шевченка |         1 |            1 |           3 | 2025-12-15 14:44:36.315486
       2 | Лісова пісня         | 9786175851029 |             1912 |   180 | 220.00 | Драма-феєрія Лесі Українки              |         2 |            1 |           9 | 2025-12-15 14:44:36.315486
       3 | Захар Беркут         | 9786175852736 |             1883 |   320 | 280.00 | Історичний роман Івана Франка           |         3 |            2 |           7 | 2025-12-15 14:44:36.315486
       4 | Тіні забутих предків | 9786175853443 |             1911 |   160 | 200.00 | Повість Михайла Коцюбинського           |         4 |            2 |           1 | 2025-12-15 14:44:36.315486
       5 | Маруся Чурай         | 9786175854150 |             1979 |   280 | 380.00 | Історичний роман у віршах Ліни Костенко |         5 |            3 |           3 | 2025-12-15 14:44:36.315486
(5 rows)

bookstore=> INSERT INTO books ...    --- небуде працювати 


## Висновки
Створення індексів є правильним кроком для великої системи, оскільки вони знижують планову вартість і час планування. Однак на цій маленькій базі даних вони не дали миттєвого відчутного прискорення, а в одному випадку навіть спричинили регресію через вибір плану.