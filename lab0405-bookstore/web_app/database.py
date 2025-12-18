import psycopg
from psycopg.rows import dict_row
import json


class DatabaseConnection:
    """Клас для роботи з PostgreSQL базою даних у веб-застосунку"""
    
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

    def get_connection(self):
        """Отримання нового з'єднання"""
        try:
            conninfo = (
                f"dbname={self.conn_params['dbname']} "
                f"user={self.conn_params['user']} "
                f"password={self.conn_params['password']} "
                f"host={self.conn_params['host']} "
                f"port={self.conn_params['port']}"
            )
            return psycopg.connect(conninfo, row_factory=dict_row)
        except Exception as e:
            print(f"❌ Помилка підключення: {e}")
            return None

    def execute_query(self, query, params=None, fetch=False, fetchone=False):
        """Виконання SQL-запиту з автоматичним керуванням з'єднанням"""
        conn = self.get_connection()
        if not conn:
            return None
        
        try:
            with conn.cursor() as cursor:
                cursor.execute(query, params)
                
                if fetchone:
                    result = cursor.fetchone()
                elif fetch:
                    result = cursor.fetchall()
                else:
                    conn.commit()
                    result = True
                
                return result
                
        except Exception as e:
            conn.rollback()
            print(f"❌ Помилка виконання запиту: {e}")
            return None
        finally:
            conn.close()

    # ==========================================
    # CRUD ОПЕРАЦІЇ ДЛЯ КНИГ
    # ==========================================

    def get_all_books(self):
        """Отримання всіх книг"""
        query = "SELECT * FROM v_books_full_info ORDER BY title"
        return self.execute_query(query, fetch=True) or []

    def get_book_by_id(self, book_id):
        """Отримання книги за ID"""
        query = "SELECT * FROM v_books_full_info WHERE book_id = %s"
        return self.execute_query(query, (book_id,), fetchone=True)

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
        
        return result[0]['book_id'] if result else None

    def update_book(self, book_id, title, price, pages, description):
        """Оновлення інформації про книгу"""
        query = """
            UPDATE books 
            SET title = %s, price = %s, pages = %s, description = %s
            WHERE book_id = %s
        """
        return self.execute_query(query, (title, price, pages, description, book_id))

    def delete_book(self, book_id):
        """Видалення книги"""
        query = "DELETE FROM books WHERE book_id = %s"
        return self.execute_query(query, (book_id,))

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
        return self.execute_query(query, fetch=True) or []

    def get_author_statistics(self):
        """Отримання статистики по всіх авторах"""
        query = "SELECT * FROM v_author_statistics ORDER BY total_books DESC"
        return self.execute_query(query, fetch=True) or []

    # ==========================================
    # ОПЕРАЦІЇ З КАТЕГОРІЯМИ
    # ==========================================

    def get_all_categories(self):
        """Отримання всіх категорій"""
        query = "SELECT * FROM categories ORDER BY name"
        return self.execute_query(query, fetch=True) or []

    # ==========================================
    # ОПЕРАЦІЇ З ВИДАВНИЦТВАМИ
    # ==========================================

    def get_all_publishers(self):
        """Отримання всіх видавництв"""
        query = "SELECT * FROM publishers ORDER BY name"
        return self.execute_query(query, fetch=True) or []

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
        return self.execute_query(query, fetch=True) or []

    def get_customer_activity(self):
        """Отримання активності всіх клієнтів"""
        query = "SELECT * FROM v_customer_activity ORDER BY total_spent DESC"
        return self.execute_query(query, fetch=True) or []

    # ==========================================
    # ОПЕРАЦІЇ З ЗАМОВЛЕННЯМИ
    # ==========================================

    def get_all_orders(self):
        """Отримання всіх замовлень"""
        query = "SELECT * FROM v_orders_detailed ORDER BY order_date DESC"
        return self.execute_query(query, fetch=True) or []

    def get_order_by_id(self, order_id):
        """Отримання замовлення за ID"""
        query = "SELECT * FROM v_orders_detailed WHERE order_id = %s"
        return self.execute_query(query, (order_id,), fetchone=True)

    def create_order(self, customer_id, books_data):
        """Створення замовлення через збережену процедуру"""
        query = "SELECT create_order(%s, %s::JSON)"
        books_json = json.dumps(books_data)
        
        result = self.execute_query(query, (customer_id, books_json), fetch=True)
        return result[0]['create_order'] if result else None

    def update_order_status(self, order_id, new_status):
        """Оновлення статусу замовлення"""
        query = "SELECT update_order_status(%s, %s)"
        return self.execute_query(query, (order_id, new_status))

    # ==========================================
    # ПОШУК ТА ФІЛЬТРАЦІЯ
    # ==========================================

    def search_books(self, search_term=None, category_id=None, 
                     min_price=None, max_price=None):
        """Пошук книг з фільтрацією"""
        query = """
            SELECT * FROM search_books(
                %s::varchar,
                %s::int,
                %s::numeric,
                %s::numeric,
                NULL::int,
                NULL::int
            )
        """
        return self.execute_query(
            query, 
            (search_term, category_id, min_price, max_price),
            fetch=True
        ) or []

    # ==========================================
    # СТАТИСТИКА
    # ==========================================

    def get_popular_books(self, limit=10):
        """Отримання популярних книг"""
        query = "SELECT * FROM v_popular_books LIMIT %s"
        return self.execute_query(query, (limit,), fetch=True) or []

    def get_category_statistics(self):
        """Статистика по категоріях"""
        query = "SELECT * FROM v_category_statistics ORDER BY total_revenue DESC"
        return self.execute_query(query, fetch=True) or []

    def get_monthly_revenue(self):
        """Дохід по місяцях"""
        query = "SELECT * FROM v_monthly_revenue"
        return self.execute_query(query, fetch=True) or []
