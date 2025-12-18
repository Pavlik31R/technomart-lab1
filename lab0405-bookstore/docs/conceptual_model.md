# Концептуальна модель: Книжковий магазин

## Сутності

### 1. Authors (Автори)
- author_id (PK)
- first_name
- last_name
- birth_date
- country
- biography

### 2. Books (Книги)
- book_id (PK)
- title
- isbn (UNIQUE)
- publication_year
- pages
- price
- description
- author_id (FK → Authors)
- publisher_id (FK → Publishers)
- category_id (FK → Categories)

### 3. Publishers (Видавництва)
- publisher_id (PK)
- name
- country
- founded_year

### 4. Categories (Категорії)
- category_id (PK)
- name
- description

### 5. Customers (Клієнти)
- customer_id (PK)
- first_name
- last_name
- email (UNIQUE)
- phone
- address

### 6. Orders (Замовлення)
- order_id (PK)
- customer_id (FK → Customers)
- order_date
- total_amount
- status

### 7. Order_Items (Позиції замовлення)
- order_item_id (PK)
- order_id (FK → Orders)
- book_id (FK → Books)
- quantity
- price

## Зв'язки

- Authors → Books (1:N)
- Publishers → Books (1:N)
- Categories → Books (1:N)
- Customers → Orders (1:N)
- Orders → Order_Items (1:N)
- Books → Order_Items (1:N)