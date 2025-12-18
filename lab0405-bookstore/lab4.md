# Звіт з лабораторної роботи №4

## Загальна інформація
- ПІБ студента:
- Група:
- Варіант Система обліку книжкового магазину
- Рівень виконання: 2 

## Опис предметної області
Система обліку книжкового магазину — це інформаційна система для управління каталогом книг, обліку замовлень та аналізу продажів.

Основні бізнес-процеси:

1. Управління каталогом книг — додавання, редагування та видалення інформації про книги

2. Облік авторів — зберігання інформації про авторів книг, їх біографії та країну 
походження

3. Управління видавництвами — інформація про видавництва, що випускають книги

4. Категоризація книг — розподіл книг за жанрами та категоріями

## Концептуальна модель
[Опис сутностей, атрибутів та зв'язків]
![ER-діаграма](../docs/conceptual_model.png)
  

## Логічна схема
[Опис таблиць та зв'язків між ними]

## Реалізація в PostgreSQL

-- Таблиця авторів
CREATE TABLE authors (
    author_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    birth_date DATE,
    country VARCHAR(50),
    biography TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Таблиця книг
CREATE TABLE books (
    book_id SERIAL PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    isbn VARCHAR(13) UNIQUE NOT NULL,
    publication_year INT CHECK (publication_year > 1000 AND 
                               publication_year <= EXTRACT(YEAR FROM CURRENT_DATE)),
    pages INT CHECK (pages > 0 AND pages <= 10000),
    price DECIMAL(10, 2) CHECK (price >= 0),
    description TEXT,
    author_id INT NOT NULL,
    publisher_id INT NOT NULL,
    category_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (author_id) REFERENCES authors(author_id) ON DELETE RESTRICT,
    FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id) ON DELETE RESTRICT,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE RESTRICT
);

-- Індекси для оптимізації
CREATE INDEX idx_books_author_id ON books(author_id);
CREATE INDEX idx_books_isbn ON books(isbn);
CREATE INDEX idx_books_publication_year ON books(publication_year);

## Налаштування Docker

version: '3.8'

services:
  postgres:
    image: postgres:15-alpine
    container_name: bookstore_db
    environment:
      POSTGRES_DB: bookstore
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: password
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./database:/docker-entrypoint-initdb.d
    restart: unless-stopped

volumes:
  postgres_data:

## Процес запуску: 

 1. Запуск контейнера
docker-compose up -d

 2. Перевірка статусу
docker-compose ps

 3. Перегляд логів
docker-compose logs postgres

 4. Підключення до бази
docker exec -it bookstore_db psql -U postgres -d bookstore

 5. Зупинка контейнера
docker-compose stop

 6. Повне видалення з даними
docker-compose down -v

## SQL-запити

1. Прості запити з фільтрацією:
-- Книги дорожче 300 грн
SELECT title, price, publication_year
FROM books
WHERE price > 300
ORDER BY price DESC;

--Результат: Відібрано книги з ціною вище 300 грн, відсортовані за спаданням ціни.

2. Запити з JOIN:
-- Книги українських авторів
SELECT 
    a.first_name || ' ' || a.last_name AS author_name,
    b.title,
    b.publication_year,
    b.price
FROM books b
INNER JOIN authors a ON b.author_id = a.author_id
WHERE a.country = 'Україна'
ORDER BY b.publication_year DESC;

--Результат: Список книг українських авторів з інформацією про автора.

3. Агрегатні запити:
-- Статистика по авторах
SELECT 
    a.last_name,
    a.country,
    COUNT(b.book_id) AS books_count,
    AVG(b.price)::DECIMAL(10,2) AS avg_price,
    SUM(b.pages) AS total_pages
FROM authors a
LEFT JOIN books b ON a.author_id = b.author_id
GROUP BY a.author_id, a.last_name, a.country
HAVING COUNT(b.book_id) > 0
ORDER BY books_count DESC;

--Результат: Статистика по кожному автору: кількість книг, середня ціна, загальна кількість сторінок.

4. Підзапити:
-- Книги дорожчі за середню ціну
SELECT 
    title,
    price,
    (SELECT AVG(price) FROM books)::DECIMAL(10,2) AS avg_price,
    (price - (SELECT AVG(price) FROM books))::DECIMAL(10,2) AS diff
FROM books
WHERE price > (SELECT AVG(price) FROM books)
ORDER BY price DESC;

--Результат: Книги з ціною вище середньої з показом різниці.

5. Складні аналітичні запити:
-- Найпопулярніші книги по продажах
SELECT 
    b.title,
    a.first_name || ' ' || a.last_name AS author,
    COUNT(oi.order_item_id) AS times_ordered,
    SUM(oi.quantity) AS total_sold,
    SUM(oi.quantity * oi.price)::DECIMAL(10,2) AS revenue
FROM books b
INNER JOIN order_items oi ON b.book_id = oi.book_id
INNER JOIN authors a ON b.author_id = a.author_id
GROUP BY b.book_id, b.title, a.first_name, a.last_name
ORDER BY total_sold DESC
LIMIT 10;

--Результат: Топ-10 книг за кількістю проданих екземплярів з розрахунком доходу.

## Консольний застосунок

Технології:

Python 3.13
psycopg 3.1.18 — драйвер PostgreSQL
Функціонал: CRUD-операції, пошук, статистика

Основні можливості:

# Приклад коду підключення
import psycopg
from psycopg.rows import dict_row

conn = psycopg.connect(
    "dbname=bookstore user=postgres password=password host=localhost",
    row_factory=dict_row
)
```

### Меню застосунку:
1. Перегляд всіх книг
2. Пошук книг
3. Додавання нової книги
4. Оновлення книги
5. Видалення книги
6. Перегляд авторів
7. Статистика по автору
8. Перегляд замовлень
9. Створення замовлення
10. Перегляд клієнтів
11. Активність клієнта
12. Популярні книги
13. Статистика по категоріях
14. Дохід по місяцях

---


## Вебзастосунок 

Скріншоти інтерфейсу:
![1.Головна сторінка](screenshots/1.Головна.png)
1. Головна сторінка 
2. Каталог книг
3. Автори 
4. Пошук книг
5. Статистика по авторах


### Технології:
- **Flask 3.0.0** — веб-фреймворк
- **HTML/CSS** — інтерфейс користувача
- **psycopg 3** — з'єднання з БД

### Структура:
```
web_app/
├── app.py              # Основний файл застосунку
├── database.py         # Робота з БД
├── templates/          # HTML-шаблони
│   ├── base.html
│   ├── index.html
│   ├── books.html
│   └── ...
└── static/
    └── style.css       # Стилі

## Висновки
Що було зроблено: 
Рівень 1 
 
Рівень 2 

Здобуті навички проєктування баз даних робота з PostgreSQL розробка застосунків контейнеризація з Docker налаштування docker-compose
