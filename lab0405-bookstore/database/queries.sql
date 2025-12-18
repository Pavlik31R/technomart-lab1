-- ==========================================
-- ПРОСТІ ЗАПИТИ З ФІЛЬТРАЦІЄЮ ТА СОРТУВАННЯМ
-- ==========================================

-- Запит 1: Книги дорожче 300 грн, відсортовані за ціною
SELECT 
    book_id,
    title,
    isbn,
    price,
    publication_year
FROM books
WHERE price > 300
ORDER BY price DESC;

-- Запит 2: Автори з України
SELECT 
    author_id,
    first_name || ' ' || last_name AS author_name,
    birth_date,
    country
FROM authors
WHERE country = 'Україна'
ORDER BY last_name;

-- Запит 3: Книги, видані після 2000 року
SELECT 
    title,
    publication_year,
    pages,
    price
FROM books
WHERE publication_year >= 2000
ORDER BY publication_year, title;

-- ==========================================
-- ЗАПИТИ З JOIN
-- ==========================================

-- Запит 4: Книги з інформацією про авторів та видавництва
SELECT 
    b.book_id,
    b.title,
    b.isbn,
    a.first_name || ' ' || a.last_name AS author_name,
    p.name AS publisher_name,
    c.name AS category_name,
    b.price
FROM books b
INNER JOIN authors a ON b.author_id = a.author_id
INNER JOIN publishers p ON b.publisher_id = p.publisher_id
INNER JOIN categories c ON b.category_id = c.category_id
ORDER BY b.title;

-- Запит 5: Замовлення клієнтів з деталями
SELECT 
    o.order_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.email,
    o.order_date,
    o.total_amount,
    o.status
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
ORDER BY o.order_date DESC;

-- Запит 6: Детальна інформація про позиції замовлень
SELECT 
    o.order_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    b.title AS book_title,
    oi.quantity,
    oi.price,
    (oi.quantity * oi.price) AS subtotal
FROM order_items oi
INNER JOIN orders o ON oi.order_id = o.order_id
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN books b ON oi.book_id = b.book_id
ORDER BY o.order_id, oi.order_item_id;

-- ==========================================
-- АГРЕГАТНІ ЗАПИТИ
-- ==========================================

-- Запит 7: Статистика по авторах
SELECT 
    a.author_id,
    a.first_name || ' ' || a.last_name AS author_name,
    a.country,
    COUNT(b.book_id) AS books_count,
    AVG(b.price)::DECIMAL(10,2) AS avg_price,
    MIN(b.price) AS min_price,
    MAX(b.price) AS max_price,
    SUM(b.pages) AS total_pages
FROM authors a
LEFT JOIN books b ON a.author_id = b.author_id
GROUP BY a.author_id, a.first_name, a.last_name, a.country
HAVING COUNT(b.book_id) > 0
ORDER BY books_count DESC, author_name;

-- Запит 8: Статистика по категоріях книг
SELECT 
    c.name AS category_name,
    COUNT(b.book_id) AS books_count,
    AVG(b.price)::DECIMAL(10,2) AS avg_price,
    SUM(b.pages) AS total_pages
FROM categories c
LEFT JOIN books b ON c.category_id = b.category_id
GROUP BY c.category_id, c.name
HAVING COUNT(b.book_id) > 0
ORDER BY books_count DESC;

-- Запит 9: Топ-5 клієнтів за загальною сумою замовлень
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.email,
    COUNT(o.order_id) AS orders_count,
    SUM(o.total_amount)::DECIMAL(10,2) AS total_spent
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email
ORDER BY total_spent DESC
LIMIT 5;

-- Запит 10: Статистика замовлень по статусам
SELECT 
    status,
    COUNT(*) AS orders_count,
    SUM(total_amount)::DECIMAL(10,2) AS total_amount,
    AVG(total_amount)::DECIMAL(10,2) AS avg_amount
FROM orders
GROUP BY status
ORDER BY orders_count DESC;

-- ==========================================
-- ЗАПИТИ З ПІДЗАПИТАМИ
-- ==========================================

-- Запит 11: Книги дорожчі за середню ціну
SELECT 
    title,
    price,
    publication_year,
    (SELECT AVG(price) FROM books)::DECIMAL(10,2) AS avg_price,
    (price - (SELECT AVG(price) FROM books))::DECIMAL(10,2) AS price_diff
FROM books
WHERE price > (SELECT AVG(price) FROM books)
ORDER BY price DESC;

-- Запит 12: Автори з кількістю книг більше середнього
SELECT 
    a.first_name || ' ' || a.last_name AS author_name,
    COUNT(b.book_id) AS books_count
FROM authors a
INNER JOIN books b ON a.author_id = b.author_id
GROUP BY a.author_id, a.first_name, a.last_name
HAVING COUNT(b.book_id) > (
    SELECT AVG(book_count)
    FROM (
        SELECT COUNT(*) AS book_count
        FROM books
        GROUP BY author_id
    ) AS subquery
)
ORDER BY books_count DESC;

-- Запит 13: Клієнти, які зробили замовлення на суму більше 1000 грн
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    c.email,
    (SELECT SUM(total_amount) 
     FROM orders 
     WHERE customer_id = c.customer_id) AS total_spent
FROM customers c
WHERE c.customer_id IN (
    SELECT customer_id
    FROM orders
    GROUP BY customer_id
    HAVING SUM(total_amount) > 1000
)
ORDER BY total_spent DESC;

-- ==========================================
-- СКЛАДНІ АНАЛІТИЧНІ ЗАПИТИ
-- ==========================================

-- Запит 14: Найпопулярніші книги по кількості замовлень
SELECT 
    b.book_id,
    b.title,
    a.first_name || ' ' || a.last_name AS author_name,
    COUNT(oi.order_item_id) AS times_ordered,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.quantity * oi.price)::DECIMAL(10,2) AS total_revenue
FROM books b
INNER JOIN order_items oi ON b.book_id = oi.book_id
INNER JOIN authors a ON b.author_id = a.author_id
GROUP BY b.book_id, b.title, a.first_name, a.last_name
ORDER BY times_ordered DESC, total_quantity_sold DESC
LIMIT 10;

-- Запит 15: Динаміка замовлень по місяцях
SELECT 
    TO_CHAR(order_date, 'YYYY-MM') AS month,
    COUNT(*) AS orders_count,
    SUM(total_amount)::DECIMAL(10,2) AS total_revenue,
    AVG(total_amount)::DECIMAL(10,2) AS avg_order_value
FROM orders
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY month;

-- Запит 16: Видавництва з найбільшою виручкою
SELECT 
    p.name AS publisher_name,
    p.country,
    COUNT(DISTINCT b.book_id) AS books_published,
    SUM(oi.quantity * oi.price)::DECIMAL(10,2) AS total_revenue,
    AVG(b.price)::DECIMAL(10,2) AS avg_book_price
FROM publishers p
INNER JOIN books b ON p.publisher_id = b.publisher_id
INNER JOIN order_items oi ON b.book_id = oi.book_id
GROUP BY p.publisher_id, p.name, p.country
ORDER BY total_revenue DESC;

-- Запит 17: Аналіз купівельної активності клієнтів
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    COUNT(DISTINCT o.order_id) AS orders_count,
    COUNT(DISTINCT oi.book_id) AS unique_books_bought,
    SUM(oi.quantity) AS total_books_quantity,
    SUM(oi.quantity * oi.price)::DECIMAL(10,2) AS total_spent,
    AVG(o.total_amount)::DECIMAL(10,2) AS avg_order_value,
    MIN(o.order_date) AS first_order_date,
    MAX(o.order_date) AS last_order_date
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_spent DESC;

-- Запит 18: Книги, які ніколи не замовлялись
SELECT 
    b.book_id,
    b.title,
    a.first_name || ' ' || a.last_name AS author_name,
    b.price,
    b.publication_year
FROM books b
INNER JOIN authors a ON b.author_id = a.author_id
WHERE b.book_id NOT IN (
    SELECT DISTINCT book_id 
    FROM order_items
)
ORDER BY b.title;