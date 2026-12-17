-- Запрос 1: список первых 10 экземпляров с книгой и автором.
-- Вход: LIMIT 10, сортировка по названию и copy_id. Ожидается 10 строк.
-- Используется для страницы в ДЗ 7 (список экземпляров).
SELECT
    c.copy_id,
    b.title AS book_title,
    a.full_name AS author,
    c.condition,
    c.status
FROM copies c
JOIN books b ON b.book_id = c.book_id
JOIN authors a ON a.author_id = b.author_id
ORDER BY b.title ASC, c.copy_id ASC
LIMIT 10;

-- Запрос 2: поиск книг по фрагменту названия среди доступных экземпляров.
-- Вход: ILIKE '%Книга №1%' и status = 'available'. Ожидаются строки.
-- Для проверки второго набора: заменить на '%Нет такой книги%' (будет 0 строк).
-- Используется для поиска на странице в ДЗ 7.
SELECT
    c.copy_id,
    b.title AS book_title,
    a.full_name AS author,
    c.status
FROM copies c
JOIN books b ON b.book_id = c.book_id
JOIN authors a ON a.author_id = b.author_id
WHERE b.title ILIKE '%Книга №1%'
  AND c.status = 'available'
ORDER BY b.title, c.copy_id
LIMIT 20;

-- Запрос 3: операции выдачи с длительностью и статусом «На руках»/«Возвращён».
-- Вход: returned_at IS NULL — открытая выдача, длительность до 2024-12-31.
-- Ожидаются и NULL, и заполненные returned_at; COALESCE заменяет NULL на текст.
-- Используется для карточки/списка операций в ДЗ 7.
SELECT
    bi.item_id,
    b.booking_id,
    cl.full_name AS client_name,
    bk.title AS book_title,
    bi.copy_id,
    bi.returned_at,
    COALESCE(bi.returned_at::text, 'не возвращён') AS returned_display,
    CASE
        WHEN bi.returned_at IS NULL THEN 'На руках'
        ELSE 'Возвращён'
    END AS status_label,
    (COALESCE(bi.returned_at, DATE '2024-12-31') - b.created_at) AS days_out
FROM booking_items bi
JOIN bookings b ON b.booking_id = bi.booking_id
JOIN clients cl ON cl.client_id = b.client_id
JOIN copies c ON c.copy_id = bi.copy_id
JOIN books bk ON bk.book_id = c.book_id
ORDER BY bi.item_id
LIMIT 20;
