INSERT INTO authors (full_name) VALUES
('Булгаков М.А.'), ('Оруэлл Дж.'), ('Роулинг Дж.'), ('Стругацкий А.'), ('Стругацкий Б.'),
('Толстой Л.Н.'), ('Достоевский Ф.М.'), ('Пушкин А.С.'), ('Лермонтов М.Ю.'), ('Гоголь Н.В.'),
('Чехов А.П.'), ('Тургенев И.С.'), ('Гончаров И.А.'), ('Салтыков-Щедрин М.Е.'), ('Некрасов Н.А.'),
('Брэдбери Р.'), ('Азимов А.'), ('Кларк А.'), ('Хайнлайн Р.'), ('Лем С.'),
('Толкин Дж.Р.Р.'), ('Мартин Дж.'), ('Сандресон Б.'), ('Лукьяненко С.'), ('Глуховский Д.');

INSERT INTO books (author_id, title, genre)
SELECT
    ((g - 1) % 25) + 1,
    'Книга №' || g,
    CASE WHEN g % 4 = 0 THEN 'фантастика'
         WHEN g % 4 = 1 THEN 'классика'
         WHEN g % 4 = 2 THEN 'фэнтези'
         ELSE 'детектив' END
FROM generate_series(1, 30) AS g;

INSERT INTO copies (book_id, condition, status)
SELECT
    ((g - 1) % 30) + 1,
    CASE WHEN g % 3 = 0 THEN 'отличное'
         WHEN g % 3 = 1 THEN 'хорошее'
         ELSE 'удовлетворительное' END,
    CASE WHEN g % 5 = 0 THEN 'issued'
         ELSE 'available' END
FROM generate_series(1, 40) AS g;

INSERT INTO clients (full_name, phone)
SELECT 'Клиент №' || g, '+7999000' || LPAD(g::text, 4, '0')
FROM generate_series(1, 25) AS g;

INSERT INTO employees (full_name, role)
SELECT 'Сотрудник №' || g,
       CASE WHEN g % 2 = 0 THEN 'библиотекарь' ELSE 'администратор' END
FROM generate_series(1, 10) AS g;

INSERT INTO bookings (client_id, employee_id, created_at, due_date)
SELECT
    ((g - 1) % 25) + 1,
    ((g - 1) % 10) + 1,
    CASE
        WHEN g = 1 THEN DATE '2024-11-01'
        WHEN g = 2 THEN DATE '2024-12-01'
        ELSE DATE '2024-11-01' + (g % 40)
    END,
    CASE
        WHEN g = 1 THEN DATE '2024-11-15'
        WHEN g = 2 THEN DATE '2024-12-15'
        ELSE DATE '2024-12-01' + (g % 30)
    END
FROM generate_series(1, 30) AS g;

INSERT INTO booking_items (booking_id, copy_id, issued_at, returned_at, cancelled_at)
SELECT
    ((g - 1) % 30) + 1,
    ((g - 1) % 40) + 1,
    DATE '2024-11-01' + (g % 20),
    CASE
        WHEN g % 3 = 0 THEN NULL
        WHEN g = 4 THEN DATE '2024-11-01'
        WHEN g = 5 THEN DATE '2024-12-01'
        ELSE DATE '2024-11-05' + (g % 20)
    END,
    CASE
        WHEN g % 7 = 0 THEN DATE '2024-11-15'
        ELSE NULL
    END
FROM generate_series(1, 45) AS g;
