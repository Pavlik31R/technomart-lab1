-- ==========================================
-- ТРИГЕРИ ДЛЯ АВТОМАТИЗАЦІЇ ПРОЦЕСІВ
-- ==========================================

-- Таблиця для аудиту змін цін
CREATE TABLE IF NOT EXISTS price_audit (
    audit_id SERIAL PRIMARY KEY,
    book_id INT NOT NULL,
    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),
    price_change DECIMAL(10,2),
    change_percent DECIMAL(5,2),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    changed_by VARCHAR(50) DEFAULT CURRENT_USER
);

-- Таблиця для логування операцій
CREATE TABLE IF NOT EXISTS operation_log (
    log_id SERIAL PRIMARY KEY,
    table_name VARCHAR(50) NOT NULL,
    operation VARCHAR(10) NOT NULL,
    record_id INT,
    old_data JSONB,
    new_data JSONB,
    performed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    performed_by VARCHAR(50) DEFAULT CURRENT_USER
);


-- Тригер 1: Логування змін цін книг
CREATE OR REPLACE FUNCTION log_price_change()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'UPDATE' AND OLD.price IS DISTINCT FROM NEW.price THEN
        INSERT INTO price_audit (
            book_id, 
            old_price, 
            new_price, 
            price_change,
            change_percent
        )
        VALUES (
            NEW.book_id,
            OLD.price,
            NEW.price,
            NEW.price - OLD.price,
            ((NEW.price - OLD.price) / OLD.price * 100)::DECIMAL(5,2)
        );
        
        RAISE NOTICE 'Ціну книги "%" змінено з % на % (% %%)', 
            NEW.title, OLD.price, NEW.price, 
            ((NEW.price - OLD.price) / OLD.price * 100)::DECIMAL(5,2);
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_log_price_change
AFTER UPDATE ON books
FOR EACH ROW
EXECUTE FUNCTION log_price_change();


-- Тригер 2: Автоматичне оновлення загальної суми замовлення
CREATE OR REPLACE FUNCTION update_order_total()
RETURNS TRIGGER AS $$
DECLARE
    v_order_id INT;
    v_total DECIMAL(10,2);
BEGIN
    -- Визначаємо order_id залежно від операції
    IF TG_OP = 'DELETE' THEN
        v_order_id := OLD.order_id;
    ELSE
        v_order_id := NEW.order_id;
    END IF;
    
    -- Розрахунок нової загальної суми
    SELECT COALESCE(SUM(quantity * price), 0)
    INTO v_total
    FROM order_items
    WHERE order_id = v_order_id;
    
    -- Оновлення загальної суми замовлення
    UPDATE orders
    SET total_amount = v_total
    WHERE order_id = v_order_id;
    
    RAISE NOTICE 'Оновлено загальну суму замовлення #%: %', v_order_id, v_total;
    
    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    ELSE
        RETURN NEW;
    END IF;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_order_total_insert
AFTER INSERT ON order_items
FOR EACH ROW
EXECUTE FUNCTION update_order_total();

CREATE TRIGGER trigger_update_order_total_update
AFTER UPDATE ON order_items
FOR EACH ROW
EXECUTE FUNCTION update_order_total();

CREATE TRIGGER trigger_update_order_total_delete
AFTER DELETE ON order_items
FOR EACH ROW
EXECUTE FUNCTION update_order_total();


-- Тригер 3: Валідація даних книги перед вставкою/оновленням
CREATE OR REPLACE FUNCTION validate_book_data()
RETURNS TRIGGER AS $$
BEGIN
    -- Перевірка року видання
    IF NEW.publication_year > EXTRACT(YEAR FROM CURRENT_DATE) THEN
        RAISE EXCEPTION 'Рік видання не може бути в майбутньому: %', NEW.publication_year;
    END IF;
    
    IF NEW.publication_year < 1000 THEN
        RAISE EXCEPTION 'Некоректний рік видання: %', NEW.publication_year;
    END IF;
    
    -- Перевірка кількості сторінок
    IF NEW.pages < 1 THEN
        RAISE EXCEPTION 'Кількість сторінок має бути більше 0';
    END IF;
    
    IF NEW.pages > 10000 THEN
        RAISE EXCEPTION 'Кількість сторінок занадто велика: %', NEW.pages;
    END IF;
    
    -- Перевірка ціни
    IF NEW.price < 0 THEN
        RAISE EXCEPTION 'Ціна не може бути від''ємною';
    END IF;
    
    IF NEW.price > 100000 THEN
        RAISE WARNING 'Ціна книги дуже висока: %', NEW.price;
    END IF;
    
    -- Перевірка формату ISBN (13 цифр)
    IF LENGTH(NEW.isbn) != 13 THEN
        RAISE EXCEPTION 'ISBN має містити рівно 13 символів';
    END IF;
    
    IF NEW.isbn !~ '^\d+$' THEN
        RAISE EXCEPTION 'ISBN має містити тільки цифри';
    END IF;
    
    -- Автоматичне обрізання пробілів з назви
    NEW.title := TRIM(NEW.title);
    
    -- Перевірка пустої назви
    IF LENGTH(NEW.title) < 1 THEN
        RAISE EXCEPTION 'Назва книги не може бути порожньою';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_validate_book
BEFORE INSERT OR UPDATE ON books
FOR EACH ROW
EXECUTE FUNCTION validate_book_data();


-- Тригер 4: Логування всіх операцій з важливими таблицями
CREATE OR REPLACE FUNCTION log_table_operations()
RETURNS TRIGGER AS $$
DECLARE
    v_old_data JSONB;
    v_new_data JSONB;
    v_record_id INT;
BEGIN
    -- Формування JSON з даними
    IF TG_OP = 'DELETE' THEN
        v_old_data := row_to_json(OLD)::JSONB;
        v_new_data := NULL;
        v_record_id := (OLD.book_id);
    ELSIF TG_OP = 'INSERT' THEN
        v_old_data := NULL;
        v_new_data := row_to_json(NEW)::JSONB;
        v_record_id := (NEW.book_id);
    ELSE -- UPDATE
        v_old_data := row_to_json(OLD)::JSONB;
        v_new_data := row_to_json(NEW)::JSONB;
        v_record_id := (NEW.book_id);
    END IF;
    
    -- Вставка в лог
    INSERT INTO operation_log (table_name, operation, record_id, old_data, new_data)
    VALUES (TG_TABLE_NAME, TG_OP, v_record_id, v_old_data, v_new_data);
    
    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    ELSE
        RETURN NEW;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Застосування тригера до таблиці books
CREATE TRIGGER trigger_log_books_operations
AFTER INSERT OR UPDATE OR DELETE ON books
FOR EACH ROW
EXECUTE FUNCTION log_table_operations();


-- Тригер 5: Запобігання видаленню книг, які є в замовленнях
CREATE OR REPLACE FUNCTION prevent_book_deletion()
RETURNS TRIGGER AS $$
DECLARE
    v_order_count INT;
BEGIN
    -- Перевірка наявності книги в замовленнях
    SELECT COUNT(*)
    INTO v_order_count
    FROM order_items
    WHERE book_id = OLD.book_id;
    
    IF v_order_count > 0 THEN
        RAISE EXCEPTION 'Неможливо видалити книгу "%" (ID: %), оскільки вона присутня в % замовленні(ях)', 
            OLD.title, OLD.book_id, v_order_count;
    END IF;
    
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_prevent_book_deletion
BEFORE DELETE ON books
FOR EACH ROW
EXECUTE FUNCTION prevent_book_deletion();


-- Тригер 6: Автоматичне встановлення статусу замовлення
CREATE OR REPLACE FUNCTION auto_set_order_status()
RETURNS TRIGGER AS $$
BEGIN
    -- Якщо статус не вказано, встановлюємо 'pending'
    IF NEW.status IS NULL THEN
        NEW.status := 'pending';
    END IF;
    
    -- Якщо загальна сума 0 або NULL, встановлюємо 'pending'
    IF NEW.total_amount IS NULL OR NEW.total_amount = 0 THEN
        NEW.status := 'pending';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_auto_set_order_status
BEFORE INSERT ON orders
FOR EACH ROW
EXECUTE FUNCTION auto_set_order_status();


-- ==========================================
-- ТЕСТУВАННЯ ТРИГЕРІВ
-- ==========================================

-- Тест 1: Зміна ціни книги (має створити запис в price_audit)
-- UPDATE books SET price = 400.00 WHERE book_id = 1;

-- Тест 2: Додавання позиції замовлення (має оновити total_amount)
-- INSERT INTO order_items (order_id, book_id, quantity, price) 
-- VALUES (1, 5, 1, 380.00);

-- Тест 3: Перевірка валідації (має викинути помилку)
-- INSERT INTO books (title, isbn, publication_year, pages, price, author_id, publisher_id, category_id)
-- VALUES ('Test', '123', 2030, -10, -50, 1, 1, 1);

-- Перегляд логів
-- SELECT * FROM price_audit ORDER BY changed_at DESC LIMIT 10;
-- SELECT * FROM operation_log ORDER BY performed_at DESC LIMIT 10;