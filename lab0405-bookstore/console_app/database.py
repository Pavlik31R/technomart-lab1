import psycopg
from psycopg.rows import dict_row
import json

class DatabaseConnection:
    """Клас для роботи з PostgreSQL базою даних"""
    
    def __init__(self, dbname='bookstore', user='postgres',
                 password='password', host='localhost', port=5432):
        self.conn_params = {
            'dbname': dbname,
            'user': user,
            'password': password,
            'host': host,
            'port': port
        }
        self.conn = None
        self.cursor = None

    def connect(self):
        """Підключення до бази даних"""
        try:
            # Спосіб 1: використання conninfo string
            conninfo = f"dbname={self.conn_params['dbname']} user={self.conn_params['user']} " \
                      f"password={self.conn_params['password']} host={self.conn_params['host']} " \
                      f"port={self.conn_params['port']}"
            self.conn = psycopg.connect(conninfo, row_factory=dict_row)
            
            # Спосіб 2 (альтернативний): використання параметрів
            # self.conn = psycopg.connect(
            #     dbname=self.conn_params['dbname'],
            #     user=self.conn_params['user'],
            #     password=self.conn_params['password'],
            #     host=self.conn_params['host'],
            #     port=self.conn_params['port'],
            #     row_factory=dict_row
            # )
            
            self.cursor = self.conn.cursor()
            print("✅ Успішне підключення до бази даних")
            return True
        except Exception as e:
            print(f"❌ Помилка підключення: {e}")
            print(f"Деталі: Переконайтеся, що Docker контейнер запущено: docker-compose ps")
            return False

    def disconnect(self):
        """Закриття з'єднання"""
        if self.cursor:
            self.cursor.close()
        if self.conn:
            self.conn.close()
            print("✅ З'єднання закрито")

    def execute_query(self, query, params=None, fetch=False):
        """Виконання SQL-запиту"""
        try:
            self.cursor.execute(query, params)
            
            if fetch:
                return self.cursor.fetchall()
            else:
                self.conn.commit()
                return True
                
        except Exception as e:
            self.conn.rollback()
            print(f"❌ Помилка виконання запиту: {e}")
            return None

    def execute_query_one(self, query, params=None):
        """Виконання запиту з поверненням одного рядка"""
        try:
            self.cursor.execute(query, params)
            return self.cursor.fetchone()
        except Exception as e:
            print(f"❌ Помилка виконання запиту: {e}")
            return None

    # ==========================================
    # CRUD ОПЕРАЦІЇ ДЛЯ КНИГ
    # ==========================================

    def get_all_books(self):
        """Отримання всіх книг"""
        query = "SELECT * FROM v_books_full_info ORDER BY title"
        return self.execute_query(query, fetch=True)

    def get_book_by_id(self, book_id):
        """Отримання книги за ID"""
        query = "SELECT * FROM v_books_full_info WHERE book_id = %s"
        return self.execute_query_one(query, (book_id,))

    def add_book(self, title, isbn, year, pages, price, description, 
                 author_id, publisher_id, category_id):
        """Додавання нової книги"""
        query = """
            INSERT INTO books (title, isbn, publication_year, pages, price, 
                             description, author_id, publisher_id, category_id)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
            RETURNING book_id
        """
        result = self.execute_query(
            query, 
            (title, isbn, year, pages, price, description, 
             author_id, publisher_id, category_id),
            fetch=True
        )
        
        if result:
            book_id = result[0]['book_id']
            print(f"✅ Книгу додано з ID: {book_id}")
            return book_id
        return None

    def update_book(self, book_id, title, price, pages, description):
        """Оновлення інформації про книгу"""
        query = """
            UPDATE books 
            SET title = %s, price = %s, pages = %s, description = %s
            WHERE book_id = %s
        """
        result = self.execute_query(query, (title, price, pages, description, book_id))
        
        if result:
            print(f"✅ Книгу ID {book_id} оновлено")
            return True
        return False

    def delete_book(self, book_id):
        """Видалення книги"""
        query = "DELETE FROM books WHERE book_id = %s"
        result = self.execute_query(query, (book_id,))
        
        if result:
            print(f"✅ Книгу ID {book_id} видалено")
            return True
        return False

    # ==========================================
    # ОПЕРАЦІЇ З АВТОРАМИ
    # ==========================================

    def get_all_authors(self):
        """Отримання всіх авторів"""
        query = """
            SELECT author_id, first_name, last_name, country, birth_date 
            FROM authors 
            ORDER BY last_name, first_name
        """
        return self.execute_query(query, fetch=True)

    def get_author_statistics(self, author_id):
        """Отримання статистики по автору"""
        query = "SELECT * FROM v_author_statistics WHERE author_id = %s"
        return self.execute_query_one(query, (author_id,))

    # ==========================================
    # ОПЕРАЦІЇ З КАТЕГОРІЯМИ
    # ==========================================

    def get_all_categories(self):
        """Отримання всіх категорій"""
        query = "SELECT * FROM categories ORDER BY name"
        return self.execute_query(query, fetch=True)

    # ==========================================
    # ОПЕРАЦІЇ З ВИДАВНИЦТВАМИ
    # ==========================================

    def get_all_publishers(self):
        """Отримання всіх видавництв"""
        query = "SELECT * FROM publishers ORDER BY name"
        return self.execute_query(query, fetch=True)

    # ==========================================
    # ОПЕРАЦІЇ З КЛІЄНТАМИ
    # ==========================================

    def get_all_customers(self):
        """Отримання всіх клієнтів"""
        query = """
            SELECT customer_id, first_name, last_name, email, phone, address 
            FROM customers 
            ORDER BY last_name, first_name
        """
        return self.execute_query(query, fetch=True)

    def get_customer_activity(self, customer_id):
        """Отримання активності клієнта"""
        query = "SELECT * FROM v_customer_activity WHERE customer_id = %s"
        return self.execute_query_one(query, (customer_id,))

    # ==========================================
    # ОПЕРАЦІЇ З ЗАМОВЛЕННЯМИ
    # ==========================================

    def get_all_orders(self):
        """Отримання всіх замовлень"""
        query = "SELECT * FROM v_orders_detailed ORDER BY order_date DESC"
        return self.execute_query(query, fetch=True)

    def create_order(self, customer_id, books_data):
        """Створення замовлення через збережену процедуру"""
        query = "SELECT create_order(%s, %s::JSON)"
        books_json = json.dumps(books_data)
        
        result = self.execute_query(query, (customer_id, books_json), fetch=True)
        
        if result:
            order_id = result[0]['create_order']
            print(f"✅ Замовлення створено з ID: {order_id}")
            return order_id
        return None

    # ==========================================
    # ПОШУК ТА ФІЛЬТРАЦІЯ
    # ==========================================

    def search_books(self, search_term=None, category_id=None, 
                    min_price=None, max_price=None):
        """Пошук книг з фільтрацією"""
        query = """
            SELECT * FROM search_books(%s, %s, %s, %s, NULL, NULL)
        """
        return self.execute_query(
            query, 
            (search_term, category_id, min_price, max_price),
            fetch=True
        )

    # ==========================================
    # СТАТИСТИКА
    # ==========================================

    def get_popular_books(self, limit=10):
        """Отримання популярних книг"""
        query = f"SELECT * FROM v_popular_books LIMIT {limit}"
        return self.execute_query(query, fetch=True)

    def get_category_statistics(self):
        """Статистика по категоріях"""
        query = "SELECT * FROM v_category_statistics ORDER BY total_revenue DESC"
        return self.execute_query(query, fetch=True)

    def get_monthly_revenue(self):
        """Дохід по місяцях"""
        query = "SELECT * FROM v_monthly_revenue"
        return self.execute_query(query, fetch=True)