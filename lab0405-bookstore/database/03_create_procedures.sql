-- ==========================================
-- ЗБЕРЕЖЕНІ ПРОЦЕДУРИ
-- ==========================================

-- Процедура 1: Створення замовлення з автоматичним розрахунком суми
CREATE OR REPLACE FUNCTION create_order(
    p_customer_id INT,
    p_books JSON -- Масив об'єктів [{book_id: 1, quantity: 2}, ...]
) RETURNS INT AS $$
DECLARE
    v_order_id INT;
    v_total_amount DECIMAL(10,2) := 0;
    v_book_item JSON;
    v_book_id INT;
    v_quantity INT;
    v_price DECIMAL(10,2);
BEGIN
    -- Перевірка існування клієнта
    IF NOT EXISTS (SELECT 1 FROM customers WHERE customer_id = p_customer_id) THEN
        RAISE EXCEPTION 'Клієнта з ID % не знайдено', p_customer_id;
    END IF;
    
    -- Створення замовлення
    INSERT INTO orders (customer_id, order_date, total_amount, status)
    VALUES (p_customer_id, CURRENT_TIMESTAMP, 0, 'pending')
    RETURNING order_id INTO v_order_id;
    
    -- Додавання позицій замовлення
    FOR v_book_item IN SELECT * FROM json_array_elements(p_books)
    LOOP
        v_book_id := (v_book_item->>'book_id')::INT;
        v_quantity := (v_book_item->>'quantity')::INT;
        
        -- Отримання ціни книги
        SELECT price INTO v_price FROM books WHERE book_id = v_book_id;
        
        IF v_price IS NULL THEN
            RAISE EXCEPTION 'Книгу з ID % не знайдено', v_book_id;
        END IF;
        
        -- Додавання позиції
        INSERT INTO order_items (order_id, book_id, quantity, price)
        VALUES (v_order_id, v_book_id, v_quantity, v_price);
        
        -- Підрахунок загальної суми
        v_total_amount := v_total_amount + (v_price * v_quantity);
    END LOOP;
    
    -- Оновлення загальної суми замовлення
    UPDATE orders 
    SET total_amount = v_total_amount
    WHERE order_id = v_order_id;
    
    RETURN v_order_id;
    
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Помилка створення замовлення: %', SQLERRM;
END;
$$ LANGUAGE plpgsql;

-- Приклад використання:
-- SELECT create_order(1, '[{"book_id": 1, "quantity": 2}, {"book_id": 3, "quantity": 1}]'::JSON);


-- Процедура 2: Оновлення статусу замовлення з валідацією
CREATE OR REPLACE FUNCTION update_order_status(
    p_order_id INT,
    p_new_status VARCHAR
) RETURNS VOID AS $$
DECLARE
    v_current_status VARCHAR;
BEGIN
    -- Перевірка існування замовлення
    SELECT status INTO v_current_status
    FROM orders
    WHERE order_id = p_order_id;
    
    IF v_current_status IS NULL THEN
        RAISE EXCEPTION 'Замовлення з ID % не знайдено', p_order_id;
    END IF;
    
    -- Перевірка валідності нового статусу
    IF p_new_status NOT IN ('pending', 'processing', 'completed', 'cancelled') THEN
        RAISE EXCEPTION 'Невалідний статус: %', p_new_status;
    END IF;
    
    -- Логіка переходів статусів
    IF v_current_status = 'completed' OR v_current_status = 'cancelled' THEN
        RAISE EXCEPTION 'Неможливо змінити статус завершеного або скасованого замовлення';
    END IF;
    
    -- Оновлення статусу
    UPDATE orders
    SET status = p_new_status
    WHERE order_id = p_order_id;
    
    RAISE NOTICE 'Статус замовлення % змінено з % на %', p_order_id, v_current_status, p_new_status;
    
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Помилка оновлення статусу: %', SQLERRM;
END;
$$ LANGUAGE plpgsql;

-- Приклад використання:
-- SELECT update_order_status(1, 'completed');


-- Процедура 3: Застосування знижки до книг автора
CREATE OR REPLACE FUNCTION apply_discount_to_author_books(
    p_author_id INT,
    p_discount_percent DECIMAL
) RETURNS TABLE(
    book_id INT,
    title VARCHAR,
    old_price DECIMAL,
    new_price DECIMAL,
    discount_amount DECIMAL
) AS $$
BEGIN
    -- Перевірка існування автора
    IF NOT EXISTS (SELECT 1 FROM authors WHERE author_id = p_author_id) THEN
        RAISE EXCEPTION 'Автора з ID % не знайдено', p_author_id;
    END IF;
    
    -- Перевірка валідності знижки
    IF p_discount_percent < 0 OR p_discount_percent > 100 THEN
        RAISE EXCEPTION 'Знижка має бути в діапазоні 0-100%%';
    END IF;
    
    -- Оновлення цін та повернення результатів
    RETURN QUERY
    UPDATE books b
    SET price = price * (1 - p_discount_percent / 100)
    WHERE b.author_id = p_author_id
    RETURNING 
        b.book_id,
        b.title,
        (price / (1 - p_discount_percent / 100))::DECIMAL(10,2) AS old_price,
        b.price AS new_price,
        (price / (1 - p_discount_percent / 100) - b.price)::DECIMAL(10,2) AS discount_amount;
        
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Помилка застосування знижки: %', SQLERRM;
END;
$$ LANGUAGE plpgsql;

-- Приклад використання:
-- SELECT * FROM apply_discount_to_author_books(1, 10);


-- Процедура 4: Отримання детальної статистики по клієнту
CREATE OR REPLACE FUNCTION get_customer_statistics(p_customer_id INT)
RETURNS TABLE(
    customer_name VARCHAR,
    email VARCHAR,
    total_orders INT,
    completed_orders INT,
    total_spent DECIMAL,
    avg_order_value DECIMAL,
    unique_books_bought INT,
    total_books_quantity INT,
    favorite_category VARCHAR,
    first_order_date TIMESTAMP,
    last_order_date TIMESTAMP,
    days_as_customer INT
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        c.first_name || ' ' || c.last_name AS customer_name,
        c.email,
        COUNT(DISTINCT o.order_id)::INT AS total_orders,
        COUNT(DISTINCT CASE WHEN o.status = 'completed' THEN o.order_id END)::INT AS completed_orders,
        COALESCE(SUM(o.total_amount), 0)::DECIMAL(10,2) AS total_spent,
        COALESCE(AVG(o.total_amount), 0)::DECIMAL(10,2) AS avg_order_value,
        COUNT(DISTINCT oi.book_id)::INT AS unique_books_bought,
        COALESCE(SUM(oi.quantity), 0)::INT AS total_books_quantity,
        (
            SELECT cat.name
            FROM order_items oi2
            JOIN orders o2 ON oi2.order_id = o2.order_id
            JOIN books b2 ON oi2.book_id = b2.book_id
            JOIN categories cat ON b2.category_id = cat.category_id
            WHERE o2.customer_id = p_customer_id
            GROUP BY cat.category_id, cat.name
            ORDER BY COUNT(*) DESC
            LIMIT 1
        ) AS favorite_category,
        MIN(o.order_date) AS first_order_date,
        MAX(o.order_date) AS last_order_date,
        COALESCE(DATE_PART('day', MAX(o.order_date) - MIN(o.order_date))::INT, 0) AS days_as_customer
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
    LEFT JOIN order_items oi ON o.order_id = oi.order_id
    WHERE c.customer_id = p_customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name, c.email;
    
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Клієнта з ID % не знайдено', p_customer_id;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Приклад використання:
-- SELECT * FROM get_customer_statistics(1);


-- Процедура 5: Пошук книг з фільтрацією
CREATE OR REPLACE FUNCTION search_books(
    p_search_term VARCHAR DEFAULT NULL,
    p_category_id INT DEFAULT NULL,
    p_min_price DECIMAL DEFAULT NULL,
    p_max_price DECIMAL DEFAULT NULL,
    p_min_year INT DEFAULT NULL,
    p_max_year INT DEFAULT NULL
)
RETURNS TABLE(
    book_id INT,
    title VARCHAR,
     (a.first_name || ' ' || a.last_name)::varchar AS author_name,    --
    category_name VARCHAR,
    publisher_name VARCHAR,
    price DECIMAL,
    publication_year INT,
    pages INT
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        b.book_id,
        b.title,
        a.first_name || ' ' || a.last_name AS author_name,
        c.name AS category_name,
        p.name AS publisher_name,
        b.price,
        b.publication_year,
        b.pages
    FROM books b
    INNER JOIN authors a ON b.author_id = a.author_id
    INNER JOIN categories c ON b.category_id = c.category_id
    INNER JOIN publishers p ON b.publisher_id = p.publisher_id
    WHERE 
        (p_search_term IS NULL OR 
         LOWER(b.title) LIKE '%' || LOWER(p_search_term) || '%' OR
         LOWER(a.first_name || ' ' || a.last_name) LIKE '%' || LOWER(p_search_term) || '%')
        AND (p_category_id IS NULL OR b.category_id = p_category_id)
        AND (p_min_price IS NULL OR b.price >= p_min_price)
        AND (p_max_price IS NULL OR b.price <= p_max_price)
        AND (p_min_year IS NULL OR b.publication_year >= p_min_year)
        AND (p_max_year IS NULL OR b.publication_year <= p_max_year)
    ORDER BY b.title;
END;
$$ LANGUAGE plpgsql;

-- Приклад використання:
-- SELECT * FROM search_books('Гаррі', NULL, NULL, NULL, NULL, NULL);
-- SELECT * FROM search_books(NULL, 10, 400, NULL, 1990, NULL);