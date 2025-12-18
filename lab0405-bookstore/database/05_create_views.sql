-- ==========================================
-- ПРЕДСТАВЛЕННЯ ДЛЯ СПРОЩЕННЯ ДОСТУПУ ДО ДАНИХ
-- ==========================================

-- Представлення 1: Повна інформація про книги
CREATE OR REPLACE VIEW v_books_full_info AS
SELECT 
    b.book_id,
    b.title,
    b.isbn,
    b.publication_year,
    b.pages,
    b.price,
    b.description,
    a.author_id,
    a.first_name || ' ' || a.last_name AS author_name,
    a.country AS author_country,
    a.birth_date AS author_birth_date,
    p.publisher_id,
    p.name AS publisher_name,
    p.country AS publisher_country,
    c.category_id,
    c.name AS category_name,
    c.description AS category_description,
    b.created_at
FROM books b
INNER JOIN authors a ON b.author_id = a.author_id
INNER JOIN publishers p ON b.publisher_id = p.publisher_id
INNER JOIN categories c ON b.category_id = c.category_id;

COMMENT ON VIEW v_books_full_info IS 'Повна інформація про книги з даними авторів, видавництв та категорій';


-- Представлення 2: Статистика по авторах
CREATE OR REPLACE VIEW v_author_statistics AS
SELECT 
    a.author_id,
    a.first_name || ' ' || a.last_name AS author_name,
    a.country,
    a.birth_date,
    COUNT(b.book_id) AS total_books,
    COALESCE(AVG(b.price), 0)::DECIMAL(10,2) AS avg_book_price,
    COALESCE(MIN(b.price), 0)::DECIMAL(10,2) AS min_book_price,
    COALESCE(MAX(b.price), 0)::DECIMAL(10,2) AS max_book_price,
    COALESCE(SUM(b.pages), 0) AS total_pages,
    MIN(b.publication_year) AS first_publication_year,
    MAX(b.publication_year) AS last_publication_year,
    -- Підрахунок загальних продажів
    COALESCE(SUM(oi.quantity), 0)::INT AS total_books_sold,
    COALESCE(SUM(oi.quantity * oi.price), 0)::DECIMAL(10,2) AS total_revenue
FROM authors a
LEFT JOIN books b ON a.author_id = b.author_id
LEFT JOIN order_items oi ON b.book_id = oi.book_id
GROUP BY a.author_id, a.first_name, a.last_name, a.country, a.birth_date;

COMMENT ON VIEW v_author_statistics IS 'Статистика по авторах: кількість книг, ціни, продажі';


-- Представлення 3: Статистика по категоріях
CREATE OR REPLACE VIEW v_category_statistics AS
SELECT 
    c.category_id,
    c.name AS category_name,
    c.description,
    COUNT(DISTINCT b.book_id) AS total_books,
    COALESCE(AVG(b.price), 0)::DECIMAL(10,2) AS avg_price,
    COALESCE(SUM(b.pages), 0) AS total_pages,
    COUNT(DISTINCT b.author_id) AS unique_authors,
    COUNT(DISTINCT b.publisher_id) AS unique_publishers,
    -- Статистика продажів
    COALESCE(SUM(oi.quantity), 0)::INT AS total_sold,
    COALESCE(SUM(oi.quantity * oi.price), 0)::DECIMAL(10,2) AS total_revenue
FROM categories c
LEFT JOIN books b ON c.category_id = b.category_id
LEFT JOIN order_items oi ON b.book_id = oi.book_id
GROUP BY c.category_id, c.name, c.description;

COMMENT ON VIEW v_category_statistics IS 'Статистика по категоріях книг';


-- Представлення 4: Детальна інформація про замовлення
CREATE OR REPLACE VIEW v_orders_detailed AS
SELECT 
    o.order_id,
    o.order_date,
    o.status,
    o.total_amount,
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.email AS customer_email,
    c.phone AS customer_phone,
    c.address AS customer_address,
    COUNT(oi.order_item_id) AS items_count,
    SUM(oi.quantity) AS total_books_quantity,
    STRING_AGG(DISTINCT b.title, ', ' ORDER BY b.title) AS books_list
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN order_items oi ON o.order_id = oi.order_id
LEFT JOIN books b ON oi.book_id = b.book_id
GROUP BY o.order_id, o.order_date, o.status, o.total_amount,
         c.customer_id, c.first_name, c.last_name, c.email, c.phone, c.address;

COMMENT ON VIEW v_orders_detailed IS 'Детальна інформація про замовлення з даними клієнтів';


-- Представлення 5: Популярні книги (рейтинг по продажах)
CREATE OR REPLACE VIEW v_popular_books AS
SELECT 
    b.book_id,
    b.title,
    b.isbn,
    a.first_name || ' ' || a.last_name AS author_name,
    c.name AS category_name,
    b.price,
    COALESCE(COUNT(DISTINCT oi.order_id), 0)::INT AS times_ordered,
    COALESCE(SUM(oi.quantity), 0)::INT AS total_quantity_sold,
    COALESCE(SUM(oi.quantity * oi.price), 0)::DECIMAL(10,2) AS total_revenue,
    COALESCE(AVG(oi.price), b.price)::DECIMAL(10,2) AS avg_selling_price
FROM books b
INNER JOIN authors a ON b.author_id = a.author_id
INNER JOIN categories c ON b.category_id = c.category_id
LEFT JOIN order_items oi ON b.book_id = oi.book_id
GROUP BY b.book_id, b.title, b.isbn, a.first_name, a.last_name, 
         c.name, b.price
ORDER BY total_quantity_sold DESC, times_ordered DESC;

COMMENT ON VIEW v_popular_books IS 'Рейтинг книг по популярності (продажі)';


-- Представлення 6: Активність клієнтів
CREATE OR REPLACE VIEW v_customer_activity AS
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.email,
    c.phone,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT CASE WHEN o.status = 'completed' THEN o.order_id END) AS completed_orders,
    COUNT(DISTINCT CASE WHEN o.status = 'pending' THEN o.order_id END) AS pending_orders,
    COALESCE(SUM(o.total_amount), 0)::DECIMAL(10,2) AS total_spent,
    COALESCE(AVG(o.total_amount), 0)::DECIMAL(10,2) AS avg_order_value,
    COUNT(DISTINCT oi.book_id) AS unique_books_bought,
    COALESCE(SUM(oi.quantity), 0)::INT AS total_books_quantity,
    MIN(o.order_date) AS first_order_date,
    MAX(o.order_date) AS last_order_date,
    CASE 
        WHEN MAX(o.order_date) IS NOT NULL 
        THEN DATE_PART('day', CURRENT_TIMESTAMP - MAX(o.order_date))::INT
        ELSE NULL
    END AS days_since_last_order
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
LEFT JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email, c.phone;

COMMENT ON VIEW v_customer_activity IS 'Активність та статистика клієнтів';


-- Представлення 7: Фінансовий звіт по місяцях
CREATE OR REPLACE VIEW v_monthly_revenue AS
SELECT 
    TO_CHAR(o.order_date, 'YYYY-MM') AS month,
    EXTRACT(YEAR FROM o.order_date)::INT AS year,
    EXTRACT(MONTH FROM o.order_date)::INT AS month_number,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS unique_customers,
    SUM(o.total_amount)::DECIMAL(10,2) AS total_revenue,
    AVG(o.total_amount)::DECIMAL(10,2) AS avg_order_value,
    SUM(oi.quantity)::INT AS total_books_sold
FROM orders o
LEFT JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status != 'cancelled'
GROUP BY TO_CHAR(o.order_date, 'YYYY-MM'), 
         EXTRACT(YEAR FROM o.order_date),
         EXTRACT(MONTH FROM o.order_date)
ORDER BY year DESC, month_number DESC;

COMMENT ON VIEW v_monthly_revenue IS 'Фінансова статистика по місяцях';


-- Представлення 8: Найдорожчі книги кожного автора
CREATE OR REPLACE VIEW v_author_most_expensive_books AS
SELECT DISTINCT ON (a.author_id)
    a.author_id,
    a.first_name || ' ' || a.last_name AS author_name,
    a.country,
    b.book_id,
    b.title AS most_expensive_book,
    b.price AS highest_price,
    b.publication_year
FROM authors a
INNER JOIN books b ON a.author_id = b.author_id
ORDER BY a.author_id, b.price DESC;

COMMENT ON VIEW v_author_most_expensive_books IS 'Найдорожча книга кожного автора';


-- ==========================================
-- ТЕСТУВАННЯ ПРЕДСТАВЛЕНЬ
-- ==========================================

-- Перегляд всіх книг з повною інформацією
-- SELECT * FROM v_books_full_info ORDER BY title LIMIT 10;

-- Топ-5 авторів по кількості книг
-- SELECT * FROM v_author_statistics ORDER BY total_books DESC LIMIT 5;

-- Статистика по категоріях
-- SELECT * FROM v_category_statistics ORDER BY total_revenue DESC;

-- Останні 10 замовлень
-- SELECT * FROM v_orders_detailed ORDER BY order_date DESC LIMIT 10;

-- Топ-10 найпопулярніших книг
-- SELECT * FROM v_popular_books LIMIT 10;

-- Найактивніші клієнти
-- SELECT * FROM v_customer_activity ORDER BY total_spent DESC LIMIT 10;

-- Дохід по місяцях
-- SELECT * FROM v_monthly_revenue;

-- Найдорожчі книги авторів
-- SELECT * FROM v_author_most_expensive_books ORDER BY highest_price DESC;