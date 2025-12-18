# Лабораторна робота 2. Створення складних SQL запитів

## Загальна інформація

**Здобувач освіти:** [Ваше ПІБ]
**Група:** [Номер групи]
**Обраний рівень складності:** [1/2/3]

## Виконання завдань

### Рівень 1

#### 1. З'єднання таблиць

**Завдання 1.1:** INNER JOIN - список товарів з категоріями та постачальниками

```sql
SELECT p.product_name, c.category_name, s.company_name, p.unit_price
FROM products p
INNER JOIN categories c ON p.category_id = c.category_id
INNER JOIN suppliers s ON p.supplier_id = s.supplier_id
ORDER BY c.category_name, p.product_name;
```

**Результат виконання:**
```
| product_name                           | category_name                | company_name                  | unit_price |
| -------------------------------------- | ---------------------------- | ----------------------------- | ---------- |
| Бездротова клавіатура Logitech MX Keys | Аксесуари та комплектуючі    | ТОВ "Львівські комп'ютери"    | 3999.00    |
| Зарядний кабель USB-C 2м               | Аксесуари та комплектуючі    | ПП "Прикарпатські технології" | 699.00     |
| Навушники Apple AirPods Pro 2          | Аксесуари та комплектуючі    | ПП "Комп'ютерні технології"   | 8999.00    |
| Nintendo Switch OLED 64GB              | Ігрові консолі та ігри       | ТОВ "Електроніка Плюс"        | 12999.00   |
| PlayStation 5 825GB                    | Ігрові консолі та ігри       | ТОВ "Мобільний світ"          | 17999.00   |
| Xbox Series X 1TB                      | Ігрові консолі та ігри       | ПАТ "Дніпро Електронікс"      | 16999.00   |
| ASUS ROG Strix G15 RTX 4060 1TB        | Ноутбуки та комп'ютери       | ТОВ "Мобільний світ"          | 42999.00   |
| Dell XPS 13 Plus Intel i7 512GB        | Ноутбуки та комп'ютери       | ПАТ "Дніпро Електронікс"      | 52999.00   |
| HP Pavilion 15 AMD Ryzen 7 512GB       | Ноутбуки та комп'ютери       | ТОВ "Запорізька електроніка"  | 28999.00   |
| Lenovo ThinkPad X1 Carbon Gen 11       | Ноутбуки та комп'ютери       | ТОВ "Львівські комп'ютери"    | 48999.00   |
| MacBook Air M2 13" 256GB Сріблястий    | Ноутбуки та комп'ютери       | ПП "Комп'ютерні технології"   | 45999.00   |
| iPad Air M2 11" 128GB Синій            | Планшети та електронні книги | ПП "Комп'ютерні технології"   | 23999.00   |
| Samsung Galaxy Tab S9+ 256GB           | Планшети та електронні книги | ТОВ "Електроніка Плюс"        | 32999.00   |
| Мікрохвильова піч Panasonic NN-ST45KW  | Побутова техніка             | ТОВ "Мобільний світ"          | 4999.00    |
| Пральна машина LG F4V5VS6W 9кг         | Побутова техніка             | ТОВ "Техно Імпорт"            | 18999.00   |
| Холодильник Samsung RB38T7762SA/UA     | Побутова техніка             | ТОВ "Електроніка Плюс"        | 28999.00   |
| Google Pixel 8 128GB Білий             | Смартфони та телефони        | ТОВ "Техно Імпорт"            | 24999.00   |
| iPhone 15 128GB Чорний                 | Смартфони та телефони        | ТОВ "Електроніка Плюс"        | 29999.00   |
| OnePlus 12 256GB Зелений               | Смартфони та телефони        | ТОВ "Електроніка Плюс"        | 22999.00   |
| Samsung Galaxy S24 256GB Фіолетовий    | Смартфони та телефони        | ПП "Комп'ютерні технології"   | 27999.00   |
| Xiaomi Redmi Note 13 Pro 128GB Синій   | Смартфони та телефони        | ТОВ "Мобільний світ"          | 12999.00   |
| LG OLED C3 65" 4K Smart TV             | Телевізори та аудіо          | ТОВ "Техно Імпорт"            | 62999.00   |
| Samsung QLED QE55Q80C 55" 4K           | Телевізори та аудіо          | ТОВ "Електроніка Плюс"        | 34999.00   |
| Sony Bravia XR A80L 55" OLED           | Телевізори та аудіо          | ПП "Комп'ютерні технології"   | 58999.00   |
| TCL C845 Mini LED 65" 4K               | Телевізори та аудіо          | ПП "Прикарпатські технології" | 29999.00   |
```

**Пояснення:** 
-- - FROM products p - основна таблиця товарів
-- - INNER JOIN categories - поєднуємо категорії (тільки рядки з відповідністю)
-- - INNER JOIN suppliers - поєднуємо постачальників
-- - Результат: 27 товарів з їхніми категоріями та постачальниками


**Завдання 1.2:** LEFT JOIN - отримати всіх клієнтів, включаючи тих, хто не має замовлень

```sql
SELECT c.contact_name, c.customer_type, r.region_name,
       COUNT(o.order_id) as order_count
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
LEFT JOIN regions r ON c.region_id = r.region_id
GROUP BY c.customer_id, c.contact_name, c.customer_type, r.region_name
ORDER BY order_count DESC;
```

**Результат виконання:**
```
| contact_name                   | customer_type | region_name              | order_count |
| ------------------------------ | ------------- | ------------------------ | ----------- |
| Петров Іван Миколайович        | individual    | м. Київ                  | 3           |
| Іванова Марія Сергіївна        | individual    | Харківська область       | 2           |
| Гриценко Наталія Володимирівна | individual    | Одеська область          | 2           |
| Кравченко Максим Олександрович | individual    | Львівська область        | 2           |
| Шевченко Віктор Олександрович  | company       | Харківська область       | 2           |
| Сидоренко Тетяна Миколаївна    | individual    | Львівська область        | 2           |
| Коваленко Андрій Петрович      | company       | м. Київ                  | 2           |
| Морозенко Сергій Миколайович   | company       | Дніпропетровська область | 2           |
| Мельник Ольга Іванівна         | individual    | Львівська область        | 2           |
| Федоренко Ірина Петрівна       | company       | м. Київ                  | 2           |
| Павленко Олексій Іванович      | individual    | Харківська область       | 2           |
| Білоус Дмитро Сергійович       | company       | Дніпропетровська область | 2           |
| Ткаченко Анна Сергіївна        | individual    | Дніпропетровська область | 2           |
| Лисенко Володимир Іванович     | company       | м. Київ                  | 2           |
| Бойко Світлана Петрівна        | individual    | Одеська область          | 2           |
```

**Пояснення:** 
-- - FROM customers c - беремо ВСІх клієнтів
-- - LEFT JOIN orders - з'єднуємо замовлення (NULL для клієнтів без замовлень)
-- - LEFT JOIN regions - додаємо назви регіонів
-- - GROUP BY + COUNT - рахуємо замовлення для кожного клієнта
-- - LEFT JOIN гарантує, що всі 15 клієнтів будуть у результаті


**Завдання 1.3:** Множинне з'єднання - детальна інформація про замовлення

```sql
SELECT 
    o.order_id,
    o.order_date,
    c.contact_name,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    ROUND(oi.quantity * oi.unit_price * (1 - oi.discount), 2) as line_total
FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    INNER JOIN products p ON oi.product_id = oi.product_id
    INNER JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
ORDER BY o.order_date DESC
LIMIT 10;
```

**Результат виконання:**
```
| order_id | order_date | contact_name                   | product_name                          | quantity | unit_price | line_total |
| -------- | ---------- | ------------------------------ | ------------------------------------- | -------- | ---------- | ---------- |
| 26       | 2024-07-22 | Бойко Світлана Петрівна        | TCL C845 Mini LED 65" 4K              | 1        | 23999.00   | 22799.05   |
| 25       | 2024-07-15 | Ткаченко Анна Сергіївна        | Sony Bravia XR A80L 55" OLED          | 1        | 58999.00   | 53099.10   |
| 24       | 2024-07-08 | Сидоренко Тетяна Миколаївна    | Мікрохвильова піч Panasonic NN-ST45KW | 5        | 699.00     | 2970.75    |
| 23       | 2024-07-01 | Шевченко Віктор Олександрович  | Samsung Galaxy S24 256GB Фіолетовий   | 2        | 27999.00   | 50398.20   |
| 23       | 2024-07-01 | Шевченко Віктор Олександрович  | iPhone 15 128GB Чорний                | 3        | 29999.00   | 79197.36   |
| 22       | 2024-06-20 | Коваленко Андрій Петрович      | Lenovo ThinkPad X1 Carbon Gen 11      | 4        | 48999.00   | 166596.60  |
| 21       | 2024-06-12 | Кравченко Максим Олександрович | Пральна машина LG F4V5VS6W 9кг        | 1        | 8999.00    | 8999.00    |
| 20       | 2024-06-05 | Павленко Олексій Іванович      | Xiaomi Redmi Note 13 Pro 128GB Синій  | 2        | 12999.00   | 23398.20   |
| 19       | 2024-05-25 | Гриценко Наталія Володимирівна | Навушники Apple AirPods Pro 2         | 1        | 16999.00   | 16999.00   |
| 18       | 2024-05-18 | Мельник Ольга Іванівна         | iPad Air M2 11" 128GB Синій           | 1        | 3999.00    | 3999.00    |
```

**Аналіз складності:** 
-- - 5 таблиць: orders → order_items → products → categories → customers
-- - INNER JOIN гарантує тільки доставлені замовлення з товарами
-- - Розраховуємо line_total з урахуванням знижки


#### 2. Агрегатні функції

**Завдання 2.1:** Підрахувати кількість товарів у кожній категорії та середню ціну

```sql
SELECT c.category_name,
       COUNT(p.product_id) as product_count,
       AVG(p.unit_price) as avg_price,
       MIN(p.unit_price) as min_price,
       MAX(p.unit_price) as max_price
FROM categories c
LEFT JOIN products p ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
ORDER BY product_count DESC;

```

**Результат виконання:**
```
| category_name                | product_count | avg_price             | min_price | max_price |
| ---------------------------- | ------------- | --------------------- | --------- | --------- |
| Ноутбуки та комп'ютери       | 5             | 43999.000000000000    | 28999.00  | 52999.00  |
| Смартфони та телефони        | 5             | 23799.000000000000    | 12999.00  | 29999.00  |
| Телевізори та аудіо          | 4             | 46749.000000000000    | 29999.00  | 62999.00  |
| Аксесуари та комплектуючі    | 3             | 4565.6666666666666667 | 699.00    | 8999.00   |
| Побутова техніка             | 3             | 17665.666666666667    | 4999.00   | 28999.00  |
| Ігрові консолі та ігри       | 3             | 15999.000000000000    | 12999.00  | 17999.00  |
| Планшети та електронні книги | 2             | 28499.000000000000    | 23999.00  | 32999.00  |
| Спортивні технології         | 0             | null                  | null      | null      |
| Фото та відео                | 0             | null                  | null      | null      |
| Розумний дім                 | 0             | null                  | null      | null      |
```

**Завдання 2.2:** Продажі за регіонами з використанням HAVING

```sql
SELECT 
    r.region_name,
    COUNT(DISTINCT o.order_id) as orders_count,
    SUM(oi.quantity) as total_units_sold,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount)), 2) as total_sales
FROM regions r
LEFT JOIN customers c ON r.region_id = c.region_id
LEFT JOIN orders o ON c.customer_id = o.customer_id AND o.order_status = 'delivered'
LEFT JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY r.region_id, r.region_name
HAVING SUM(oi.quantity) > 0
ORDER BY total_sales DESC;

```

**Результат виконання:**
```
| region_name              | orders_count | total_units_sold | total_sales |
| ------------------------ | ------------ | ---------------- | ----------- |
| м. Київ                  | 6            | 25               | 622387.68   |
| Дніпропетровська область | 4            | 12               | 361779.15   |
| Харківська область       | 6            | 16               | 333315.00   |
| Одеська область          | 4            | 4                | 90796.05    |
| Львівська область        | 6            | 13               | 64062.75    |
```
**Завдання 2.3:**  Знайти постачальників з кількістю товарів більше 2
```
SELECT 
    s.company_name,
    s.contact_name,
    s.city,
    COUNT(p.product_id) as product_count,
    ROUND(AVG(p.unit_price), 2) as avg_price,
    SUM(p.units_in_stock) as total_stock
FROM suppliers s
LEFT JOIN products p ON s.supplier_id = p.supplier_id
GROUP BY s.supplier_id, s.company_name, s.contact_name, s.city
HAVING COUNT(p.product_id) > 2
ORDER BY product_count DESC;
```
**Результат виконання:**

| company_name                | contact_name                 | city   | product_count | avg_price | total_stock |
| --------------------------- | ---------------------------- | ------ | ------------- | --------- | ----------- |
| ТОВ "Електроніка Плюс"      | Петренко Микола Іванович     | Київ   | 6             | 27165.67  | 72          |
| ПП "Комп'ютерні технології" | Іваненко Олена Петрівна      | Львів  | 5             | 33199.00  | 85          |
| ТОВ "Мобільний світ"        | Коваленко Андрій Сергійович  | Харків | 4             | 19749.00  | 85          |
| ТОВ "Техно Імпорт"          | Шевченко Марія Олександрівна | Одеса  | 3             | 35665.67  | 29          |

#### 3. Базові підзапити

**Завдання 3.1:** Знайти товари з ціною вищою за середню ціну товарів у своїй категорії

```sql
SELECT p.product_name, p.unit_price, c.category_name
FROM products p
INNER JOIN categories c ON p.category_id = c.category_id
WHERE p.unit_price > (
    SELECT AVG(p2.unit_price)
    FROM products p2
    WHERE p2.category_id = p.category_id
)
ORDER BY c.category_name, p.unit_price DESC;
```

**Результат виконання:**
```
| product_name                        | unit_price | category_name                |
| ----------------------------------- | ---------- | ---------------------------- |
| Навушники Apple AirPods Pro 2       | 8999.00    | Аксесуари та комплектуючі    |
| PlayStation 5 825GB                 | 17999.00   | Ігрові консолі та ігри       |
| Xbox Series X 1TB                   | 16999.00   | Ігрові консолі та ігри       |
| Dell XPS 13 Plus Intel i7 512GB     | 52999.00   | Ноутбуки та комп'ютери       |
| Lenovo ThinkPad X1 Carbon Gen 11    | 48999.00   | Ноутбуки та комп'ютери       |
| MacBook Air M2 13" 256GB Сріблястий | 45999.00   | Ноутбуки та комп'ютери       |
| Samsung Galaxy Tab S9+ 256GB        | 32999.00   | Планшети та електронні книги |
| Холодильник Samsung RB38T7762SA/UA  | 28999.00   | Побутова техніка             |
| Пральна машина LG F4V5VS6W 9кг      | 18999.00   | Побутова техніка             |
| iPhone 15 128GB Чорний              | 29999.00   | Смартфони та телефони        |
| Samsung Galaxy S24 256GB Фіолетовий | 27999.00   | Смартфони та телефони        |
| Google Pixel 8 128GB Білий          | 24999.00   | Смартфони та телефони        |
| LG OLED C3 65" 4K Smart TV          | 62999.00   | Телевізори та аудіо          |
| Sony Bravia XR A80L 55" OLED        | 58999.00   | Телевізори та аудіо          |

```

**Завдання 3.2:** Отримати клієнтів, які мали замовлення у 2024 році (підзапит з IN)
```sql
SELECT 
    c.customer_id,
    c.contact_name,
    c.customer_type,
    c.registration_date
FROM customers c
WHERE c.customer_id IN (
    SELECT DISTINCT customer_id
    FROM orders
    WHERE EXTRACT(YEAR FROM order_date) = 2024
)
ORDER BY c.contact_name;

```

**Результат виконання:**
```
| customer_id | contact_name                   | customer_type | registration_date |
| ----------- | ------------------------------ | ------------- | ----------------- |
| 7           | Білоус Дмитро Сергійович       | company       | 2023-02-28        |
| 14          | Бойко Світлана Петрівна        | individual    | 2023-07-03        |
| 6           | Гриценко Наталія Володимирівна | individual    | 2023-04-12        |
| 2           | Іванова Марія Сергіївна        | individual    | 2023-02-20        |
| 3           | Коваленко Андрій Петрович      | company       | 2023-01-10        |
| 11          | Кравченко Максим Олександрович | individual    | 2023-06-10        |
| 13          | Лисенко Володимир Іванович     | company       | 2023-01-05        |
| 4           | Мельник Ольга Іванівна         | individual    | 2023-03-05        |
| 15          | Морозенко Сергій Миколайович   | company       | 2023-02-14        |
| 9           | Павленко Олексій Іванович      | individual    | 2023-03-22        |
| 1           | Петров Іван Миколайович        | individual    | 2023-01-15        |
| 8           | Сидоренко Тетяна Миколаївна    | individual    | 2023-05-18        |
| 12          | Ткаченко Анна Сергіївна        | individual    | 2023-04-25        |
| 10          | Федоренко Ірина Петрівна       | company       | 2022-12-08        |
| 5           | Шевченко Віктор Олександрович  | company       | 2022-11-15        |
```

**Завдання 3.3:** Додати до списку товарів інформацію про загальну кількість продажів (підзапит в SELECT)

```sql
SELECT 
    p.product_name,
    p.unit_price,
    (SELECT COUNT(DISTINCT order_id)
     FROM order_items
     WHERE product_id = p.product_id) as orders_count,
    (SELECT COALESCE(SUM(quantity), 0)
     FROM order_items
     WHERE product_id = p.product_id) as total_units_sold,
    (SELECT COALESCE(ROUND(SUM(unit_price * quantity * (1 - discount)), 2), 0)
     FROM order_items
     WHERE product_id = p.product_id) as total_revenue
FROM products p
WHERE p.discontinued = false
ORDER BY total_revenue DESC
LIMIT 10;

```

**Результат виконання:**
```
| product_name                        | unit_price | orders_count | total_units_sold | total_revenue |
| ----------------------------------- | ---------- | ------------ | ---------------- | ------------- |
| MacBook Air M2 13" 256GB Сріблястий | 45999.00   | 3            | 15               | 572687.55     |
| Lenovo ThinkPad X1 Carbon Gen 11    | 48999.00   | 2            | 7                | 295953.96     |
| Dell XPS 13 Plus Intel i7 512GB     | 52999.00   | 3            | 6                | 277184.77     |
| LG OLED C3 65" 4K Smart TV          | 62999.00   | 2            | 3                | 168837.32     |
| ASUS ROG Strix G15 RTX 4060 1TB     | 42999.00   | 3            | 4                | 153936.42     |
| Samsung QLED QE55Q80C 55" 4K        | 34999.00   | 2            | 5                | 145595.84     |
| iPhone 15 128GB Чорний              | 29999.00   | 2            | 4                | 109196.36     |
| Sony Bravia XR A80L 55" OLED        | 58999.00   | 2            | 2                | 106198.20     |
| Samsung Galaxy S24 256GB Фіолетовий | 27999.00   | 2            | 3                | 77557.23      |
| iPad Air M2 11" 128GB Синій         | 23999.00   | 5            | 19               | 67583.10      |

```
-- ПОЯСНЕННЯ:
-- - Три підзапити в SELECT для кожного товару обчислюють:
--   1) orders_count - в скільки замовленнях був цей товар
--   2) total_units_sold - скільки всього одиниць продано
--   3) total_revenue - загальний дохід від товару
-- - COALESCE - для обробки NULL (якщо товар ніколи не продавався)



### Рівень 2

#### 4. Складні з'єднання

**Завдання 4.1:** RIGHT JOIN - аналіз категорій та товарів

```sql
SELECT c.category_name,
       COUNT(p.product_id) as products_count,
       COALESCE(AVG(p.unit_price), 0) as avg_price
FROM products p
RIGHT JOIN categories c ON p.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY products_count DESC;
```

**Результат виконання:**
```
| category_name                | products_count | avg_price             |
| ---------------------------- | -------------- | --------------------- |
| Ноутбуки та комп'ютери       | 5              | 43999.000000000000    |
| Смартфони та телефони        | 5              | 23799.000000000000    |
| Телевізори та аудіо          | 4              | 46749.000000000000    |
| Аксесуари та комплектуючі    | 3              | 4565.6666666666666667 |
| Побутова техніка             | 3              | 17665.666666666667    |
| Ігрові консолі та ігри       | 3              | 15999.000000000000    |
| Планшети та електронні книги | 2              | 28499.000000000000    |
| Спортивні технології         | 0              | 0                     |
| Фото та відео                | 0              | 0                     |
| Розумний дім                 | 0              | 0                     |

```

**Завдання 4.2:** Self-join для знаходження співробітників та їх керівників

```sql
SELECT e1.first_name || ' ' || e1.last_name as employee,
       e1.title as employee_title,
       e2.first_name || ' ' || e2.last_name as manager,
       e2.title as manager_title
FROM employees e1
LEFT JOIN employees e2 ON e1.reports_to = e2.employee_id
ORDER BY e2.last_name, e1.last_name;
```

**Результат виконання:**
```
| employee           | employee_title         | manager            | manager_title         |
| ------------------ | ---------------------- | ------------------ | --------------------- |
| Дмитро Білоус      | Менеджер зі складу     | Сергій Іваненко    | Менеджер з закупівель |
| Тетяна Сидоренко   | Спеціаліст з логістики | Сергій Іваненко    | Менеджер з закупівель |
| Наталія Гриценко   | Менеджер з продажу     | Марія Коваленко    | Менеджер з продажу    |
| Андрій Мельник     | Менеджер з продажу     | Марія Коваленко    | Менеджер з продажу    |
| Сергій Іваненко    | Менеджер з закупівель  | Олександр Петренко | Генеральний директор  |
| Марія Коваленко    | Менеджер з продажу     | Олександр Петренко | Генеральний директор  |
| Ольга Шевченко     | Головний бухгалтер     | Олександр Петренко | Генеральний директор  |
| Олександр Петренко | Генеральний директор   | null               | null                  |

```



#### 5. Віконні функції

**Завдання 5.1:** Ранжування товарів за ціною в категоріях

```sql
SELECT p.product_name,
       c.category_name,
       p.unit_price,
       RANK() OVER (PARTITION BY c.category_name ORDER BY p.unit_price DESC) as price_rank,
       DENSE_RANK() OVER (PARTITION BY c.category_name ORDER BY p.unit_price DESC) as price_dense_rank,
       ROW_NUMBER() OVER (PARTITION BY c.category_name ORDER BY p.unit_price DESC) as row_num
FROM products p
JOIN categories c ON p.category_id = c.category_id
ORDER BY c.category_name, p.unit_price DESC;

```

**Результат виконання:**
```
| product_name                           | category_name                | unit_price | price_rank | price_dense_rank | row_num |
| -------------------------------------- | ---------------------------- | ---------- | ---------- | ---------------- | ------- |
| Навушники Apple AirPods Pro 2          | Аксесуари та комплектуючі    | 8999.00    | 1          | 1                | 1       |
| Бездротова клавіатура Logitech MX Keys | Аксесуари та комплектуючі    | 3999.00    | 2          | 2                | 2       |
| Зарядний кабель USB-C 2м               | Аксесуари та комплектуючі    | 699.00     | 3          | 3                | 3       |
| PlayStation 5 825GB                    | Ігрові консолі та ігри       | 17999.00   | 1          | 1                | 1       |
| Xbox Series X 1TB                      | Ігрові консолі та ігри       | 16999.00   | 2          | 2                | 2       |
| Nintendo Switch OLED 64GB              | Ігрові консолі та ігри       | 12999.00   | 3          | 3                | 3       |
| Dell XPS 13 Plus Intel i7 512GB        | Ноутбуки та комп'ютери       | 52999.00   | 1          | 1                | 1       |
| Lenovo ThinkPad X1 Carbon Gen 11       | Ноутбуки та комп'ютери       | 48999.00   | 2          | 2                | 2       |
| MacBook Air M2 13" 256GB Сріблястий    | Ноутбуки та комп'ютери       | 45999.00   | 3          | 3                | 3       |
| ASUS ROG Strix G15 RTX 4060 1TB        | Ноутбуки та комп'ютери       | 42999.00   | 4          | 4                | 4       |
| HP Pavilion 15 AMD Ryzen 7 512GB       | Ноутбуки та комп'ютери       | 28999.00   | 5          | 5                | 5       |
| Samsung Galaxy Tab S9+ 256GB           | Планшети та електронні книги | 32999.00   | 1          | 1                | 1       |
| iPad Air M2 11" 128GB Синій            | Планшети та електронні книги | 23999.00   | 2          | 2                | 2       |
| Холодильник Samsung RB38T7762SA/UA     | Побутова техніка             | 28999.00   | 1          | 1                | 1       |
| Пральна машина LG F4V5VS6W 9кг         | Побутова техніка             | 18999.00   | 2          | 2                | 2       |
| Мікрохвильова піч Panasonic NN-ST45KW  | Побутова техніка             | 4999.00    | 3          | 3                | 3       |
| iPhone 15 128GB Чорний                 | Смартфони та телефони        | 29999.00   | 1          | 1                | 1       |
| Samsung Galaxy S24 256GB Фіолетовий    | Смартфони та телефони        | 27999.00   | 2          | 2                | 2       |
| Google Pixel 8 128GB Білий             | Смартфони та телефони        | 24999.00   | 3          | 3                | 3       |
| OnePlus 12 256GB Зелений               | Смартфони та телефони        | 22999.00   | 4          | 4                | 4       |
| Xiaomi Redmi Note 13 Pro 128GB Синій   | Смартфони та телефони        | 12999.00   | 5          | 5                | 5       |
| LG OLED C3 65" 4K Smart TV             | Телевізори та аудіо          | 62999.00   | 1          | 1                | 1       |
| Sony Bravia XR A80L 55" OLED           | Телевізори та аудіо          | 58999.00   | 2          | 2                | 2       |
| Samsung QLED QE55Q80C 55" 4K           | Телевізори та аудіо          | 34999.00   | 3          | 3                | 3       |
| TCL C845 Mini LED 65" 4K               | Телевізори та аудіо          | 29999.00   | 4          | 4                | 4       |

```
-- - PARTITION BY c.category_name - розбиваємо товари на групи по категоріях
-- - ORDER BY p.unit_price DESC - сортуємо по ціні спадаючи в кожній групі
-- - RANK() - видає рангу з пропусками (якби були однакові ціни)
-- - DENSE_RANK() - видає рангу без пропусків
-- - ROW_NUMBER() - просто нумерує рядк

**Завдання 5.2:** Порівняти замовлення кожного клієнта з попереднім за датою (LAG та LEAD)

```sql
SELECT 
    o.order_date,
    COUNT(DISTINCT o.order_id) as orders_today,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount)), 2) as revenue_today,
    LAG(ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount)), 2)) OVER (
        ORDER BY o.order_date
    ) as revenue_previous_day,
    LEAD(ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount)), 2)) OVER (
        ORDER BY o.order_date
    ) as revenue_next_day,
    ROUND(
        SUM(oi.unit_price * oi.quantity * (1 - oi.discount)) - 
        LAG(SUM(oi.unit_price * oi.quantity * (1 - oi.discount))) OVER (
            ORDER BY o.order_date
        ), 2
    ) as revenue_change
FROM orders o
LEFT JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY o.order_date
ORDER BY o.order_date;

```

**Результат виконання:**
```
| order_date | orders_today | revenue_today | revenue_previous_day | revenue_next_day | revenue_change |
| ---------- | ------------ | ------------- | -------------------- | ---------------- | -------------- |
| 2024-01-15 | 1            | 13747.05      | null                 | 90396.30         | null           |
| 2024-01-20 | 1            | 90396.30      | 13747.05             | 38998.00         | 76649.25       |
| 2024-01-22 | 1            | 38998.00      | 90396.30             | 9698.00          | -51398.30      |
| 2024-02-01 | 1            | 9698.00       | 38998.00             | 88318.16         | -29300.00      |
| 2024-02-10 | 1            | 88318.16      | 9698.00              | 17999.00         | 78620.16       |
| 2024-02-18 | 1            | 17999.00      | 88318.16             | 140154.66        | -70319.16      |
| 2024-02-25 | 1            | 140154.66     | 17999.00             | 25397.00         | 122155.66      |
| 2024-03-05 | 1            | 25397.00      | 140154.66            | 27159.03         | -114757.66     |
| 2024-03-12 | 1            | 27159.03      | 25397.00             | 80197.40         | 1762.03        |
| 2024-03-18 | 1            | 80197.40      | 27159.03             | 12999.00         | 53038.37       |
| 2024-03-25 | 1            | 12999.00      | 80197.40             | 36548.05         | -67198.40      |
| 2024-04-02 | 1            | 36548.05      | 12999.00             | 213491.25        | 23549.05       |
| 2024-04-08 | 1            | 213491.25     | 36548.05             | 32999.00         | 176943.20      |
| 2024-04-15 | 1            | 32999.00      | 213491.25            | 131977.34        | -180492.25     |
| 2024-04-22 | 1            | 131977.34     | 32999.00             | 57959.08         | 98978.34       |
| 2024-05-01 | 1            | 57959.08      | 131977.34            | 25846.05         | -74018.26      |
| 2024-05-10 | 1            | 25846.05      | 57959.08             | 3999.00          | -32113.03      |
| 2024-05-18 | 1            | 3999.00       | 25846.05             | 16999.00         | -21847.05      |
| 2024-05-25 | 1            | 16999.00      | 3999.00              | 23398.20         | 13000.00       |
| 2024-06-05 | 1            | 23398.20      | 16999.00             | 8999.00          | 6399.20        |
| 2024-06-12 | 1            | 8999.00       | 23398.20             | 166596.60        | -14399.20      |
| 2024-06-20 | 1            | 166596.60     | 8999.00              | 129595.56        | 157597.60      |
| 2024-07-01 | 1            | 129595.56     | 166596.60            | 2970.75          | -37001.04      |
| 2024-07-08 | 1            | 2970.75       | 129595.56            | 53099.10         | -126624.81     |
| 2024-07-15 | 1            | 53099.10      | 2970.75              | 22799.05         | 50128.35       |
| 2024-07-22 | 1            | 22799.05      | 53099.10             | null             | -30300.05      |

```
**Пояснення:** 

-- - LAG() - повертає дохід ПОПЕРЕДНЬОГО дня
-- - LEAD() - повертає дохід НАСТУПНОГО дня
-- - revenue_change - різниця між сьогоднішнім і вчорашнім доходом
-- - ORDER BY o.order_date - визначає порядок послідовності днів
-- - NULL для першого дня (немає попереднього) і за межами діапазону

## Висновки

**Самооцінка**: [ваша оцінка роботи, 3-5]

**Обгрунтування**: [обґрунтування самооцінки]
