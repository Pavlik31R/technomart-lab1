from flask import Flask, render_template, request, redirect, url_for, flash
from database import DatabaseConnection
import json

app = Flask(__name__)
app.secret_key = 'your-secret-key-change-in-production-2024'

# Ініціалізація підключення до БД
db = DatabaseConnection(
    dbname='bookstore',
    user='postgres',
    password='password',
    host='localhost',
    port=5432
)

# ==========================================
# ГОЛОВНА СТОРІНКА
# ==========================================

@app.route('/')
def index():
    """Головна сторінка з статистикою"""
    popular_books = db.get_popular_books(5)
    category_stats = db.get_category_statistics()
    monthly_revenue = db.get_monthly_revenue()
    
    # Підрахунок загальної статистики
    all_books = db.get_all_books()
    all_orders = db.get_all_orders()
    
    stats = {
        'total_books': len(all_books),
        'total_orders': len(all_orders),
        'completed_orders': len([o for o in all_orders if o['status'] == 'completed']),
        'total_revenue': sum(o['total_amount'] for o in all_orders if o['status'] != 'cancelled')
    }
    
    return render_template('index.html', 
                         stats=stats,
                         popular_books=popular_books,
                         category_stats=category_stats[:5],
                         monthly_revenue=monthly_revenue[:6])

# ==========================================
# КНИГИ
# ==========================================

@app.route('/books')
def books():
    """Список всіх книг"""
    books_list = db.get_all_books()
    return render_template('books.html', books=books_list)

@app.route('/books/add', methods=['GET', 'POST'])
def add_book():
    """Додавання нової книги"""
    if request.method == 'POST':
        try:
            title = request.form['title']
            isbn = request.form['isbn']
            year = int(request.form['year'])
            pages = int(request.form['pages'])
            price = float(request.form['price'])
            description = request.form.get('description', None)
            author_id = int(request.form['author_id'])
            publisher_id = int(request.form['publisher_id'])
            category_id = int(request.form['category_id'])
            
            book_id = db.add_book(title, isbn, year, pages, price, description,
                                 author_id, publisher_id, category_id)
            
            if book_id:
                flash('✅ Книгу успішно додано!', 'success')
                return redirect(url_for('books'))
            else:
                flash('❌ Помилка додавання книги', 'error')
        except Exception as e:
            flash(f'❌ Помилка: {str(e)}', 'error')
    
    # Отримання даних для форми
    authors = db.get_all_authors()
    publishers = db.get_all_publishers()
    categories = db.get_all_categories()
    
    return render_template('add_book.html', 
                         authors=authors,
                         publishers=publishers,
                         categories=categories)

@app.route('/books/edit/<int:book_id>', methods=['GET', 'POST'])
def edit_book(book_id):
    """Редагування книги"""
    if request.method == 'POST':
        try:
            title = request.form['title']
            price = float(request.form['price'])
            pages = int(request.form['pages'])
            description = request.form.get('description', None)
            
            if db.update_book(book_id, title, price, pages, description):
                flash('✅ Книгу успішно оновлено!', 'success')
                return redirect(url_for('books'))
            else:
                flash('❌ Помилка оновлення книги', 'error')
        except Exception as e:
            flash(f'❌ Помилка: {str(e)}', 'error')
    
    book = db.get_book_by_id(book_id)
    if not book:
        flash('❌ Книгу не знайдено', 'error')
        return redirect(url_for('books'))
    
    return render_template('edit_book.html', book=book)

@app.route('/books/delete/<int:book_id>')
def delete_book(book_id):
    """Видалення книги"""
    try:
        if db.delete_book(book_id):
            flash('✅ Книгу успішно видалено!', 'success')
        else:
            flash('❌ Помилка видалення книги', 'error')
    except Exception as e:
        flash(f'❌ Помилка: {str(e)}', 'error')
    
    return redirect(url_for('books'))

@app.route('/books/search', methods=['GET', 'POST'])
def search_books():
    """Пошук книг"""
    if request.method == 'POST':
        search_term = request.form.get('search_term', None) or None
        category_id = request.form.get('category_id', None)
        category_id = int(category_id) if category_id else None
        
        min_price = request.form.get('min_price', None)
        min_price = float(min_price) if min_price else None
        
        max_price = request.form.get('max_price', None)
        max_price = float(max_price) if max_price else None
        
        results = db.search_books(search_term, category_id, min_price, max_price)
        categories = db.get_all_categories()
        
        return render_template('search_books.html', 
                             books=results,
                             categories=categories,
                             search_performed=True)
    
    categories = db.get_all_categories()
    return render_template('search_books.html', 
                         books=[],
                         categories=categories,
                         search_performed=False)

# ==========================================
# АВТОРИ
# ==========================================

@app.route('/authors')
def authors():
    """Список авторів зі статистикою"""
    authors_stats = db.get_author_statistics()
    return render_template('authors.html', authors=authors_stats)

# ==========================================
# КАТЕГОРІЇ
# ==========================================

@app.route('/categories')
def categories():
    """Статистика по категоріях"""
    category_stats = db.get_category_statistics()
    return render_template('categories.html', categories=category_stats)

# ==========================================
# КЛІЄНТИ
# ==========================================

@app.route('/customers')
def customers():
    """Список клієнтів"""
    customer_activity = db.get_customer_activity()
    return render_template('customers.html', customers=customer_activity)

# ==========================================
# ЗАМОВЛЕННЯ
# ==========================================

@app.route('/orders')
def orders():
    """Список замовлень"""
    orders_list = db.get_all_orders()
    return render_template('orders.html', orders=orders_list)

@app.route('/orders/create', methods=['GET', 'POST'])
def create_order():
    """Створення нового замовлення"""
    if request.method == 'POST':
        try:
            customer_id = int(request.form['customer_id'])
            books_json = request.form['books_data']
            books_data = json.loads(books_json)
            
            order_id = db.create_order(customer_id, books_data)
            
            if order_id:
                flash(f'✅ Замовлення #{order_id} успішно створено!', 'success')
                return redirect(url_for('orders'))
            else:
                flash('❌ Помилка створення замовлення', 'error')
        except Exception as e:
            flash(f'❌ Помилка: {str(e)}', 'error')
    
    customers_list = db.get_all_customers()
    books_list = db.get_all_books()
    
    return render_template('create_order.html', 
                         customers=customers_list,
                         books=books_list)

@app.route('/orders/status/<int:order_id>', methods=['POST'])
def update_order_status(order_id):
    """Оновлення статусу замовлення"""
    try:
        new_status = request.form['status']
        if db.update_order_status(order_id, new_status):
            flash(f'✅ Статус замовлення #{order_id} оновлено!', 'success')
        else:
            flash('❌ Помилка оновлення статусу', 'error')
    except Exception as e:
        flash(f'❌ Помилка: {str(e)}', 'error')
    
    return redirect(url_for('orders'))

# ==========================================
# СТАТИСТИКА
# ==========================================

@app.route('/statistics')
def statistics():
    """Детальна статистика"""
    popular_books = db.get_popular_books(10)
    category_stats = db.get_category_statistics()
    monthly_revenue = db.get_monthly_revenue()
    author_stats = db.get_author_statistics()
    
    return render_template('statistics.html',
                         popular_books=popular_books,
                         category_stats=category_stats,
                         monthly_revenue=monthly_revenue,
                         author_stats=author_stats)

# ==========================================
# ОБРОБКА ПОМИЛОК
# ==========================================

@app.errorhandler(404)
def page_not_found(e):
    return render_template('404.html'), 404

@app.errorhandler(500)
def internal_error(e):
    return render_template('500.html'), 500

# ==========================================
# ЗАПУСК ЗАСТОСУНКУ
# ==========================================

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)