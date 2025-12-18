# Лабораторна робота 1

## Робота з СУБД PostgreSQL та основи SQL

------------------------------------------------------------------------

## Загальна інформація

**Здобувач освіти:**
Павлік Роман Віталійович 
**Група:**
ІПЗ-33 
**Обраний рівень складності:** 2

------------------------------------------------------------------------

# Виконання завдань

## 1. Список таблиць

### Запит:

``` sql
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;
```

### Результат:

У базі даних містяться такі таблиці:\
**categories, customers, employees, order_items, orders, products,
regions, suppliers**

**Скріншот:**\
![Скріншот таблиць](screenshots/01-tables.png)

------------------------------------------------------------------------

## 2. Отримати всі записи з таблиці `customers`

### Запит:

``` sql
SELECT * FROM customers;
```

### Результат:

Отримано список усіх клієнтів (15 записів).

**Скріншот:**\
![Скріншот customers](screenshots/02-customers.png)

------------------------------------------------------------------------

## 3. Вивести назви товарів і їхні ціни

``` sql
SELECT product_name, unit_price
FROM products;

```

**Скріншот:**\
![products](screenshots/03-products.png)

------------------------------------------------------------------------

## 4. Контактні дані співробітників

``` sql
SELECT first_name, last_name, phone, email FROM employees;
```

![employees](screenshots/04-employees.png)

------------------------------------------------------------------------

## 5. WHERE умови

### 5.1 Київ

``` sql
SELECT * FROM customers WHERE city = 'Київ';
```

![05-1](screenshots/05-1.png)

### 5.2 \>25000

``` sql
SELECT 
    product_name, 
    unit_price, 
    units_in_stock
FROM products 
WHERE unit_price > 25000;
```
### Результат:
ми отримаємо список дорогих товарів:

![5.2](screenshots/5.2.png)


### 5.3 delivered

``` sql
SELECT 
    order_id, 
    order_date, 
    customer_id, 
    employee_id, 
    order_status, 
    shipped_date
FROM orders 
WHERE order_status = 'delivered';
```
### Результат:
список замовлень, які мають статус delivered (доставлені), відсортовані за датою замовлення:

![5.3](screenshots/5.3.png)

### 5.4 продаж

``` sql
SELECT 
    employee_id, 
    first_name, 
    last_name, 
    title, 
    city, 
    phone
FROM employees 
WHERE title ILIKE '%продаж%';
```
### Результат:
список співробітників, які відповідають критерію пошуку (де title ILIKE '%продаж%'):

![5.4](screenshots/5.4.png)

------------------------------------------------------------------------

## 6. ORDER BY

     Select -- 1. Сортування Товарів за Зростанням Ціни 
    product_name, 
    unit_price, 
    units_in_stock
FROM products 
ORDER BY unit_price ASC;

![6.1](screenshots/6.1.png)

-- 2. Сортування Клієнтів за Алфавітом 
SELECT 
    contact_name, 
    city, 
    email, 
    customer_type
FROM customers 
ORDER BY contact_name ASC;

![6.2](screenshots/6.2.png)
    
  -- 3. Сортування Замовлень від Нових до Старих
SELECT 
    order_id, 
    order_date, 
    order_status, 
    customer_id
FROM orders 
ORDER BY order_date DESC;

![6.3](screenshots/6.3.png)

------------------------------------------------------------------------

## 7. LIMIT

  --10 Найдорожчих Товарів    
SELECT 
    product_name, 
    unit_price
FROM products 
ORDER BY unit_price DESC 
LIMIT 10;

![7.1](screenshots/7.1.png)

--5 Останніх Замовлень
SELECT 
    order_id, 
    order_date, 
    order_status, 
    customer_id
FROM orders 
ORDER BY order_date DESC 
LIMIT 5;

![7.2](screenshots/7.2.png)

-- Перші 8 Клієнтів за Алфавітом
 SELECT 
    contact_name, 
    city,
    email
FROM customers 
ORDER BY contact_name ASC 
LIMIT 8;

![7.3](screenshots/7.3.png)

------------------------------------------------------------------------

# РІВЕНЬ 2

## 8. LIKE

--Клієнти, чиї імена починаються на "Іван"
SELECT 
    contact_name, 
    city, 
    email
FROM customers 
WHERE contact_name ILIKE 'Іван%';

![8.1](screenshots/8.1.png)

--Товари, в назві яких є "phone" або "телефон"
SELECT 
    product_name, 
    unit_price, 
    category_id
FROM products 
WHERE 
    product_name ILIKE '%phone%' OR product_name ILIKE '%телефон%';

![8.2](screenshots/8.2.png)   

--Власні Запити з LIKE

--Пошук співробітників, чиє прізвище закінчується на "енко"
SELECT 
    last_name, 
    first_name, 
    title
FROM employees 
WHERE last_name ILIKE '%енко';

![8.3](screenshots/8.3.png)   

--Пошук постачальників, у назві компанії яких міститься "комп'ютер"
SELECT 
    company_name, 
    city, 
    phone
FROM suppliers 
WHERE company_name ILIKE '%комп''ютер%';

![8.4](screenshots/8.4.png)  

--
SELECT 
    company_name, 
    contact_name, 
    city
FROM customers 
WHERE company_name ILIKE 'ТОВ "Технології%'; -- Причина цього в тому, що я дуже точно вказав шаблон:

![8.5](screenshots/8.5.png)  

## 9. AND OR NOT

--Знайти товари дорожчі за 15000 грн І дешевші за 50000 грн.
SELECT 
    product_name, 
    unit_price, 
    units_in_stock
FROM products 
WHERE 
    unit_price > 15000 AND unit_price < 50000
ORDER BY unit_price DESC;

![8.6](screenshots/8.6.png)  

--Вивести клієнтів з Києва або Львова, які є юридичними особами.
SELECT 
    contact_name, 
    company_name, 
    city, 
    customer_type
FROM customers 
WHERE 
    city IN ('Київ', 'Львів') 
    AND customer_type = 'company';  

![8.7](screenshots/8.7.png)    

## 10. IN BETWEEN NULL

--Вивести клієнтів з міст Київ, Харків, Одеса, Дніпро.
SELECT 
    contact_name, 
    city, 
    customer_type, 
    phone
FROM customers 
WHERE 
    city IN ('Київ', 'Харків', 'Одеса', 'Дніпро')
ORDER BY city, contact_name;

![8.8](screenshots/8.8.png)    

--Знайти товари в ціновому діапазоні від 10000 до 30000 грн.
SELECT 
    product_name, 
    unit_price, 
    units_in_stock
FROM products 
WHERE 
    unit_price BETWEEN 10000.00 AND 30000.00
ORDER BY unit_price ASC;

![8.9](screenshots/8.9.png)    
  
## 11. Комбіновані умови
--5 складних запитів

--Знайти 5 смартфонів ціна яких знаходиться в діапазоні від 10000 до 30000 грн, і відсортувати їх за спаданням ціни.
SELECT
    p.product_name,
    p.unit_price,
    p.units_in_stock,
    c.category_name
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE
    p.category_id = 1 -- Категорія 1: Смартфони та телефони
    AND p.unit_price BETWEEN 10000.00 AND 30000.00
ORDER BY p.unit_price DESC
LIMIT 5;

![11.1](screenshots/11.1.png) 

--Знайти клієнтів типу 'company', які не проживають у Києві, але чиї компанії містять у назві слово "Техно".
SELECT
    contact_name,
    company_name,
    city,
    customer_type
FROM customers
WHERE
    customer_type = 'company'
    AND NOT city IN ('Київ', 'Львів') -- Використовуємо NOT IN для виключення
    AND (
        company_name ILIKE '%Технології%' OR company_name ILIKE '%ТехноМарт%'
    );


![11.2](screenshots/11.2.png)    

--Недоставлені Замовлення з Дніпра та Одеси, Оформлені Менеджером №2
SELECT
    o.order_id,
    o.order_date,
    o.order_status,
    o.ship_city,
    e.first_name || ' ' || e.last_name AS employee_name
FROM orders o
JOIN employees e ON o.employee_id = e.employee_id
WHERE
    o.order_status NOT IN ('delivered', 'cancelled') -- Виключаємо вже доставлені/скасовані
    AND o.ship_city IN ('Дніпро', 'Одеса') -- Обмежуємо міста
    AND o.employee_id = 2
ORDER BY o.order_date DESC;

![11.3](screenshots/11.3.png)  

--Знайти ноутбуки, які є в наявності а в їхній назві міститься або "MacBook", або "Dell", або "ROG"
SELECT
    product_name,
    units_in_stock,
    unit_price
FROM products
WHERE
    units_in_stock > 0
    AND (
        product_name ILIKE '%MacBook%'
        OR product_name ILIKE '%Dell%'
        OR product_name ILIKE '%ROG%'
    )
ORDER BY units_in_stock DESC;

![11.4](screenshots/11.4.png) 

--Показати товари, які мають кількість на замовлення (units_on_order > 0), але не належать до категорій 'Аксесуари та комплектуючі' (ID=8) або 'Побутова техніка' (ID=4).
SELECT
    p.product_name,
    p.units_on_order,
    c.category_name
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE
    p.units_on_order > 0 -- Фільтруємо ті, що в очікуванні
    AND p.category_id NOT IN (4, 8) -- Виключаємо Аксесуари та Побут. техніку
ORDER BY p.units_on_order DESC;

![11.5](screenshots/11.5.png) 


## 12. Сортування та пагінація

--Сортування за Кілька Полями: Прибутковість Товарів
SELECT
    c.category_name,
    p.product_name,
    p.unit_price,
    p.units_in_stock
FROM products p
JOIN categories c ON p.category_id = c.category_id
ORDER BY
    c.category_name ASC,  -- 1. Сортування за назвою категорії (A-Z)
    p.unit_price DESC;    -- 2. Сортування за ціною (від більшої до меншої)


![12.1](screenshots/12.1.png) 


--Показати співробітників, сортуючи їх спочатку за посадою (алфавітний порядок), а потім за датою найму (від найновішого до найстарішого).
SELECT
    first_name || ' ' || last_name AS full_name,
    title,
    hire_date
FROM employees
ORDER BY
    title ASC,        -- 1. Сортування за посадою (A-Z)
    hire_date DESC;   -- 2. Сортування за датою найму (новіші першими)


![12.2](screenshots/12.2.png) 

--Показати всіх клієнтів, відсортованих спочатку за типом клієнта (юридичні особи першими), а потім за містом (алфавітний порядок).
SELECT
    contact_name,
    company_name,
    customer_type,
    city
FROM customers
ORDER BY
    customer_type ASC, -- 1. Сортування за типом клієнта (company/individual)
    city ASC;          -- 2. Сортування за містом (A-Z)


![12.3](screenshots/12.3.png) 


--Пагінація

--Вивести другу сторінку (замовлення з 11-го по 20-е) найновіших замовлень. Припускаємо, що розмір сторінки – 10 записів.
SELECT
    order_id,
    order_date,
    order_status
FROM orders
ORDER BY order_date DESC -- Обов'язкове сортування
LIMIT 10   -- Кількість записів на сторінці
OFFSET 10; -- Пропустити перші 10 записів (тобто почати з 11-го)


![12.4](screenshots/12.4.png) 


--Вивести третю сторінку клієнтів за алфавітом, якщо розмір сторінки – 5 записів.
SELECT
    customer_id,
    contact_name,
    city
FROM customers
ORDER BY contact_name ASC -- Обов'язкове сортування
LIMIT 5    -- Кількість записів на сторінці
OFFSET 10; -- Пропустити перші 10 записів (5*2)


![12.5](screenshots/12.5.png) 


------------------------------------------------------------------------

# Висновки

**Самооцінка:** 
**Обґрунтування:**

