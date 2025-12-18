from database import DatabaseConnection
import os
import json

def clear_screen():
    """Очищення екрану консолі"""
    os.system('cls' if os.name == 'nt' else 'clear')

def print_header(title):
    """Виведення заголовку"""
    print("\n" + "=" * 80)
    print(f"  {title}")
    print("=" * 80)

def print_books_table(books):
    """Виведення таблиці книг"""
    if not books:
        print("\n❌ Книги не знайдено")
        return

    print("\n" + "-" * 140)
    print(f"{'ID':<5} {'Назва':<35} {'Автор':<25} {'Категорія':<20} {'Рік':<6} {'Ціна':<10}")
    print("-" * 140)
    
    for book in books:
        title = book['title'][:33] + '..' if len(book['title']) > 35 else book['title']
        author = book['author_name'][:23] + '..' if len(book['author_name']) > 25 else book['author_name']
        category = book['category_name'][:18] + '..' if len(book['category_name']) > 20 else book['category_name']
        
        print(f"{book['book_id']:<5} {title:<35} {author:<25} {category:<20} "
              f"{book['publication_year']:<6} {book['price']:<10.2f} грн")
    
    print("-" * 140)
    print(f"Всього: {len(books)} книг(и)")

def print_authors_table(authors):
    """Виведення таблиці авторів"""
    if not authors:
        print("\n❌ Автори не знайдено")
        return

    print("\n" + "-" * 100)
    print(f"{'ID':<5} {'Ім\'я':<20} {'Прізвище':<20} {'Країна':<30} {'Дата народження':<20}")
    print("-" * 100)
    
    for author in authors:
        birth_date = str(author['birth_date']) if author['birth_date'] else 'Невідомо'
        print(f"{author['author_id']:<5} {author['first_name']:<20} "
              f"{author['last_name']:<20} {author['country']:<30} {birth_date:<20}")
    
    print("-" * 100)

def print_orders_table(orders):
    """Виведення таблиці замовлень"""
    if not orders:
        print("\n❌ Замовлення не знайдено")
        return

    print("\n" + "-" * 120)
    print(f"{'ID':<5} {'Клієнт':<30} {'Дата':<20} {'Сума':<12} {'Статус':<15} {'Книг':<8}")
    print("-" * 120)
    
    for order in orders:
        customer = order['customer_name'][:28] + '..' if len(order['customer_name']) > 30 else order['customer_name']
        date = str(order['order_date'])[:19]
        
        status_emoji = {
            'pending': '⏳',
            'processing': '🔄',
            'completed': '✅',
            'cancelled': '❌'
        }
        
        status_display = f"{status_emoji.get(order['status'], '')} {order['status']}"
        
        print(f"{order['order_id']:<5} {customer:<30} {date:<20} "
              f"{order['total_amount']:<12.2f} {status_display:<15} {order['items_count']:<8}")
    
    print("-" * 120)

def main_menu():
    """Головне меню"""
    print_header("🏪 СИСТЕМА УПРАВЛІННЯ КНИЖКОВИМ МАГАЗИНОМ")
    print("\n📚 КНИГИ:")
    print("  1. Переглянути всі книги")
    print("  2. Пошук книг")
    print("  3. Додати нову книгу")
    print("  4. Оновити книгу")
    print("  5. Видалити книгу")
    
    print("\n👥 АВТОРИ:")
    print("  6. Переглянути авторів")
    print("  7. Статистика по автору")
    
    print("\n📋 ЗАМОВЛЕННЯ:")
    print("  8. Переглянути замовлення")
    print("  9. Створити замовлення")
    
    print("\n👤 КЛІЄНТИ:")
    print("  10. Переглянути клієнтів")
    print("  11. Активність клієнта")
    
    print("\n📊 СТАТИСТИКА:")
    print("  12. Популярні книги")
    print("  13. Статистика по категоріях")
    print("  14. Дохід по місяцях")
    
    print("\n  0. Вихід")
    print("\n" + "=" * 80)
    
    return input("\n👉 Оберіть опцію: ")

def view_all_books(db):
    """Перегляд всіх книг"""
    print_header("📚 ВСІ КНИГИ")
    books = db.get_all_books()
    print_books_table(books)

def search_books_menu(db):
    """Меню пошуку книг"""
    print_header("🔍 ПОШУК КНИГ")
    
    print("\n1. Пошук за назвою/автором")
    print("2. Фільтрація за категорією")
    print("3. Фільтрація за ціною")
    print("4. Комбінований пошук")
    
    choice = input("\nОберіть тип пошуку: ")
    
    search_term = None
    category_id = None
    min_price = None
    max_price = None
    
    if choice == '1':
        search_term = input("Введіть назву книги або ім'я автора: ")
    
    elif choice == '2':
        categories = db.get_all_categories()
        print("\nДоступні категорії:")
        for cat in categories:
            print(f"  {cat['category_id']}. {cat['name']}")
        category_id = int(input("\nВведіть ID категорії: "))
    
    elif choice == '3':
        min_price = float(input("Мінімальна ціна (або Enter для пропуску): ") or 0)
        max_price_input = input("Максимальна ціна (або Enter для пропуску): ")
        max_price = float(max_price_input) if max_price_input else None
    
    elif choice == '4':
        search_term = input("Пошуковий запит (або Enter): ") or None
        
        categories = db.get_all_categories()
        print("\nКатегорії:")
        for cat in categories:
            print(f"  {cat['category_id']}. {cat['name']}")
        cat_input = input("ID категорії (або Enter): ")
        category_id = int(cat_input) if cat_input else None
        
        price_input = input("Мінімальна ціна (або Enter): ")
        min_price = float(price_input) if price_input else None
        
        price_input = input("Максимальна ціна (або Enter): ")
        max_price = float(price_input) if price_input else None
    
    results = db.search_books(search_term, category_id, min_price, max_price)
    print_books_table(results)

def add_book_menu(db):
    """Додавання нової книги"""
    print_header("➕ ДОДАВАННЯ НОВОЇ КНИГИ")
    
    # Вибір автора
    authors = db.get_all_authors()
    print("\nАвтори:")
    print_authors_table(authors)
    author_id = int(input("\nID автора: "))
    
    # Вибір видавництва
    publishers = db.get_all_publishers()
    print("\nВидавництва:")
    for pub in publishers:
        print(f"  {pub['publisher_id']}. {pub['name']} ({pub['country']})")
    publisher_id = int(input("\nID видавництва: "))
    
    # Вибір категорії
    categories = db.get_all_categories()
    print("\nКатегорії:")
    for cat in categories:
        print(f"  {cat['category_id']}. {cat['name']}")
    category_id = int(input("\nID категорії: "))
    
    # Введення даних книги
    print("\n" + "-" * 80)
    title = input("Назва книги: ")
    isbn = input("ISBN (13 цифр): ")
    year = int(input("Рік видання: "))
    pages = int(input("Кількість сторінок: "))
    price = float(input("Ціна: "))
    description = input("Опис (або Enter для пропуску): ") or None
    
    # Додавання книги
    book_id = db.add_book(title, isbn, year, pages, price, description,
                         author_id, publisher_id, category_id)
    
    if book_id:
        print(f"\n✅ Книгу успішно додано з ID: {book_id}")

def update_book_menu(db):
    """Оновлення книги"""
    print_header("✏️ ОНОВЛЕННЯ КНИГИ")
    
    books = db.get_all_books()
    print_books_table(books)
    
    book_id = int(input("\nВведіть ID книги для оновлення: "))
    
    book = db.get_book_by_id(book_id)
    if not book:
        print("\n❌ Книгу не знайдено")
        return
    
    print(f"\nПоточні дані:")
    print(f"  Назва: {book['title']}")
    print(f"  Ціна: {book['price']} грн")
    print(f"  Сторінок: {book['pages']}")
    print(f"  Опис: {book['description'] or 'Немає'}")
    
    print("\n" + "-" * 80)
    title = input("Нова назва (або Enter для збереження): ") or book['title']
    
    price_input = input("Нова ціна (або Enter): ")
    price = float(price_input) if price_input else book['price']
    
    pages_input = input("Нова кількість сторінок (або Enter): ")
    pages = int(pages_input) if pages_input else book['pages']
    
    description = input("Новий опис (або Enter): ") or book['description']
    
    if db.update_book(book_id, title, price, pages, description):
        print("\n✅ Книгу успішно оновлено")

def delete_book_menu(db):
    """Видалення книги"""
    print_header("🗑️ ВИДАЛЕННЯ КНИГИ")
    
    books = db.get_all_books()
    print_books_table(books)
    
    book_id = int(input("\nВведіть ID книги для видалення: "))
    
    book = db.get_book_by_id(book_id)
    if not book:
        print("\n❌ Книгу не знайдено")
        return
    
    print(f"\n⚠️  Ви збираєтесь видалити книгу:")
    print(f"  ID: {book['book_id']}")
    print(f"  Назва: {book['title']}")
    print(f"  Автор: {book['author_name']}")
    
    confirm = input("\nВи впевнені? (так/ні): ").lower()
    
    if confirm == 'так':
        if db.delete_book(book_id):
            print("\n✅ Книгу успішно видалено")
    else:
        print("\n❌ Видалення скасовано")

def view_authors(db):
    """Перегляд авторів"""
    print_header("👥 АВТОРИ")
    authors = db.get_all_authors()
    print_authors_table(authors)

def author_statistics_menu(db):
    """Статистика по автору"""
    print_header("📊 СТАТИСТИКА ПО АВТОРУ")
    
    authors = db.get_all_authors()
    print_authors_table(authors)
    
    author_id = int(input("\nВведіть ID автора: "))
    
    stats = db.get_author_statistics(author_id)
    
    if stats:
        print("\n" + "=" * 80)
        print(f"Автор: {stats['author_name']}")
        print(f"Країна: {stats['country']}")
        print("-" * 80)
        print(f"Всього книг: {stats['total_books']}")
        print(f"Середня ціна: {stats['avg_book_price']:.2f} грн")
        print(f"Діапазон цін: {stats['min_book_price']:.2f} - {stats['max_book_price']:.2f} грн")
        print(f"Всього сторінок: {stats['total_pages']}")
        print(f"Роки публікацій: {stats['first_publication_year']} - {stats['last_publication_year']}")
        print(f"Продано книг: {stats['total_books_sold']}")
        print(f"Загальний дохід: {stats['total_revenue']:.2f} грн")
        print("=" * 80)

def view_orders(db):
    """Перегляд замовлень"""
    print_header("📋 ЗАМОВЛЕННЯ")
    orders = db.get_all_orders()
    print_orders_table(orders)

def create_order_menu(db):
    """Створення замовлення"""
    print_header("➕ СТВОРЕННЯ ЗАМОВЛЕННЯ")
    
    # Вибір клієнта
    customers = db.get_all_customers()
    print("\nКлієнти:")
    for cust in customers:
        print(f"  {cust['customer_id']}. {cust['first_name']} {cust['last_name']} - {cust['email']}")
    
    customer_id = int(input("\nID клієнта: "))
    
    # Додавання книг до замовлення
    books_data = []
    
    while True:
        print("\n" + "-" * 80)
        books = db.get_all_books()
        print_books_table(books)
        
        book_id = input("\nID книги (або 'done' для завершення): ")
        
        if book_id.lower() == 'done':
            break
        
        quantity = int(input("Кількість: "))
        
        books_data.append({
            'book_id': int(book_id),
            'quantity': quantity
        })
        
        print(f"✅ Додано до замовлення")
    
    if books_data:
        order_id = db.create_order(customer_id, books_data)
        if order_id:
            print(f"\n✅ Замовлення успішно створено з ID: {order_id}")
    else:
        print("\n❌ Замовлення порожнє")

def view_customers(db):
    """Перегляд клієнтів"""
    print_header("👤 КЛІЄНТИ")
    customers = db.get_all_customers()
    
    print("\n" + "-" * 120)
    print(f"{'ID':<5} {'Ім\'я':<20} {'Прізвище':<20} {'Email':<30} {'Телефон':<15}")
    print("-" * 120)
    
    for cust in customers:
        print(f"{cust['customer_id']:<5} {cust['first_name']:<20} {cust['last_name']:<20} "
              f"{cust['email']:<30} {cust['phone'] or 'Немає':<15}")
    
    print("-" * 120)

def customer_activity_menu(db):
    """Активність клієнта"""
    print_header("📊 АКТИВНІСТЬ КЛІЄНТА")
    
    view_customers(db)
    
    customer_id = int(input("\nВведіть ID клієнта: "))
    
    activity = db.get_customer_activity(customer_id)
    
    if activity:
        print("\n" + "=" * 80)
        print(f"Клієнт: {activity['customer_name']}")
        print(f"Email: {activity['email']}")
        print("-" * 80)
        print(f"Всього замовлень: {activity['total_orders']}")
        print(f"Завершені: {activity['completed_orders']}")
        print(f"В обробці: {activity['pending_orders']}")
        print(f"Загальна сума: {activity['total_spent']:.2f} грн")
        print(f"Середній чек: {activity['avg_order_value']:.2f} грн")
        print(f"Унікальних книг: {activity['unique_books_bought']}")
        print(f"Всього книг: {activity['total_books_quantity']}")
        
        if activity['first_order_date']:
            print(f"Перше замовлення: {activity['first_order_date']}")
            print(f"Останнє замовлення: {activity['last_order_date']}")
            print(f"Днів з останнього замовлення: {activity['days_since_last_order']}")
        
        print("=" * 80)

def popular_books_menu(db):
    """Популярні книги"""
    print_header("🏆 ПОПУЛЯРНІ КНИГИ")
    
    limit = int(input("Скільки книг показати? (за замовчуванням 10): ") or 10)
    
    books = db.get_popular_books(limit)
    
    print("\n" + "-" * 120)
    print(f"{'#':<4} {'Назва':<35} {'Автор':<25} {'Замовлень':<12} {'Продано':<10} {'Дохід':<12}")
    print("-" * 120)
    
    for idx, book in enumerate(books, 1):
        title = book['title'][:33] + '..' if len(book['title']) > 35 else book['title']
        author = book['author_name'][:23] + '..' if len(book['author_name']) > 25 else book['author_name']
        
        print(f"{idx:<4} {title:<35} {author:<25} {book['times_ordered']:<12} "
              f"{book['total_quantity_sold']:<10} {book['total_revenue']:<12.2f}")
    
    print("-" * 120)

def category_statistics_menu(db):
    """Статистика по категоріях"""
    print_header("📊 СТАТИСТИКА ПО КАТЕГОРІЯХ")
    
    stats = db.get_category_statistics()
    
    print("\n" + "-" * 120)
    print(f"{'Категорія':<30} {'Книг':<8} {'Сер. ціна':<12} {'Продано':<10} {'Дохід':<12}")
    print("-" * 120)
    
    for stat in stats:
        print(f"{stat['category_name']:<30} {stat['total_books']:<8} "
              f"{stat['avg_price']:<12.2f} {stat['total_sold']:<10} {stat['total_revenue']:<12.2f}")
    
    print("-" * 120)

def monthly_revenue_menu(db):
    """Дохід по місяцях"""
    print_header("📈 ДОХІД ПО МІСЯЦЯХ")
    
    revenue = db.get_monthly_revenue()
    
    print("\n" + "-" * 100)
    print(f"{'Місяць':<10} {'Замовлень':<12} {'Клієнтів':<12} {'Дохід':<15} {'Сер. чек':<12}")
    print("-" * 100)
    
    for rev in revenue:
        print(f"{rev['month']:<10} {rev['total_orders']:<12} {rev['unique_customers']:<12} "
              f"{rev['total_revenue']:<15.2f} {rev['avg_order_value']:<12.2f}")
    
    print("-" * 100)

def main():
    """Головна функція"""
    db = DatabaseConnection()
    
    if not db.connect():
        print("Неможливо продовжити без підключення до БД")
        return
    
    try:
        while True:
            choice = main_menu()
            
            if choice == '0':
                print("\n👋 Дякуємо за використання системи!")
                break
            
            elif choice == '1':
                view_all_books(db)
            elif choice == '2':
                search_books_menu(db)
            elif choice == '3':
                add_book_menu(db)
            elif choice == '4':
                update_book_menu(db)
            elif choice == '5':
                delete_book_menu(db)
            elif choice == '6':
                view_authors(db)
            elif choice == '7':
                author_statistics_menu(db)
            elif choice == '8':
                view_orders(db)
            elif choice == '9':
                create_order_menu(db)
            elif choice == '10':
                view_customers(db)
            elif choice == '11':
                customer_activity_menu(db)
            elif choice == '12':
                popular_books_menu(db)
            elif choice == '13':
                category_statistics_menu(db)
            elif choice == '14':
                monthly_revenue_menu(db)
            else:
                print("\n❌ Невірна опція!")
            
            input("\n⏸️  Натисніть Enter для продовження...")
    
    finally:
        db.disconnect()

if __name__ == "__main__":
    main()