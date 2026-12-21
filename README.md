# Итоговый проект: Книгообмен

## ДЗ 1 — Идея сервиса и проектирование БД

- **Направление:** Каталог и обмен
- **Название сервиса:** «Книгообмен»
- **Сотрудник:** Библиотекарь
- **Задача сотрудника:** находить клиента, проверять доступность экземпляров книги и оформлять бронь/выдачу на его имя.

### Сценарий работы
1. Библиотекарь ищет книгу по названию или автору.
2. Система показывает статус экземпляров.
3. Библиотекарь находит клиента и выбирает доступные экземпляры.
4. Оформляется бронь (`bookings`) и позиции (`booking_items`), статус экземпляров меняется на «забронирован»/«выдан».

### Правила данных
- Одна бронь может включать несколько экземпляров (M:N через `booking_items`).
- Один экземпляр может встречаться в разных бронях в разное время.
- `returned_at` может быть `NULL`, если книга ещё не возвращена.
- `phone` клиента уникален.

### Вопрос для будущего отчёта
**Какие выдачи просрочены на выбранную дату?**

### Таблицы (7)
- `authors` (author_id PK, full_name)
- `books` (book_id PK, author_id FK → authors, title, genre)
- `copies` (copy_id PK, book_id FK → books, condition, status CHECK)
- `clients` (client_id PK, full_name, phone UNIQUE)
- `employees` (employee_id PK, full_name, role)
- `bookings` (booking_id PK, client_id FK → clients, employee_id FK → employees, created_at, due_date, CHECK due_date >= created_at)
- `booking_items` (item_id PK, booking_id FK → bookings ON DELETE CASCADE, copy_id FK → copies, returned_at NULL)

### Связи
- 1:N: authors → books; books → copies; clients → bookings; employees → bookings; bookings → booking_items; copies → booking_items.
- M:N: bookings ↔ copies через `booking_items`.

### Нормализация
Авторы вынесены в `authors`, экземпляры — в `copies`, позиции брони — в `booking_items`, чтобы не дублировать данные и избежать аномалий.

### Жизненный цикл экземпляра (бронь и фактическая выдача)
- `available` → `booked`: экземпляр забронирован клиентом (сотрудник оформил бронь).
- `booked` → `issued`: сотрудник зафиксировал дату фактической выдачи (`issued_at`) и выдал книгу.
- `issued` → `available`: книга возвращена, фиксируется `returned_at`.
- Отмена брони до выдачи: в позиции ставится `cancelled_at`, статус экземпляра возвращается в `available`.
- Если экземпляр уже в статусе `issued`, отмена брони невозможна — допускается только возврат.

### Ограничения БД
- `UNIQUE (booking_id, copy_id)` в `booking_items` — запрет повторного добавления одного экземпляра в одну бронь.
- `CHECK (due_date >= created_at)` в `bookings` — плановая дата возврата не раньше даты оформления.
- Частичный уникальный индекс `idx_active_copy` по `booking_items(copy_id) WHERE returned_at IS NULL AND cancelled_at IS NULL` — защита от одновременной активной брони/выдачи одного экземпляра нескольким клиентам.
- Статус экземпляра в `copies.status` меняется только в транзакции с проверкой, что он был `available`.

### Дата фактической выдачи для отчёта
- В `booking_items` добавлено поле `issued_at DATE NULL`.
- В отчёт о просрочках попадают только фактически выданные экземпляры (`issued_at IS NOT NULL`), с учётом `returned_at` (включая возврат позже контрольной даты).



---

## ДЗ 2 — Создание таблиц и наполнение БД

### ER-диаграмма (Mermaid)

```mermaid
erDiagram
    AUTHORS ||--o{ BOOKS : "пишет (1:N)"
    BOOKS ||--o{ COPIES : "имеет экземпляры (1:N)"
    CLIENTS ||--o{ BOOKINGS : "оформляет (1:N)"
    EMPLOYEES ||--o{ BOOKINGS : "создаёт (1:N)"
    BOOKINGS ||--o{ BOOKING_ITEMS : "содержит (1:N)"
    COPIES ||--o{ BOOKING_ITEMS : "входит в (1:N)"

    AUTHORS { int author_id PK  varchar full_name }
    BOOKS { int book_id PK  int author_id FK  varchar title  varchar genre }
    COPIES { int copy_id PK  int book_id FK  varchar condition  varchar status }
    CLIENTS { int client_id PK  varchar full_name  varchar phone }
    EMPLOYEES { int employee_id PK  varchar full_name  varchar role }
    BOOKINGS { int booking_id PK  int client_id FK  int employee_id FK  date created_at  date due_date }
    BOOKING_ITEMS { int item_id PK  int booking_id FK  int copy_id FK  date returned_at }
```

### Количество строк после `seed.sql`
| Таблица | Строк |
|---|---:|
| authors | 25 |
| books | 30 |
| copies | 40 |
| clients | 25 |
| employees | 10 |
| bookings | 30 |
| booking_items | 45 |

### Проверки ограничений
1. FK: `INSERT INTO booking_items (booking_id, copy_id) VALUES (1, 9999);` → `violates foreign key constraint "booking_items_copy_id_fkey"`.
2. UNIQUE: дубль телефона `+79990000001` → `duplicate key value violates unique constraint "clients_phone_key"`.
3. CHECK: `UPDATE copies SET status = 'lost' WHERE copy_id = 1;` → `violates check constraint "copies_status_check"`.

### Особые случаи
- NULL в `booking_items.returned_at` (открытые выдачи).
- Экземпляр `copy_id = 40` не участвует в бронях.
- Даты на границах: `2024-11-01` и `2024-12-01`.
- У сотрудников разное число броней.

---

## ДЗ 3 — Запросы для работы с данными

Файл: `queries.sql`.

1. **Список из связанных таблиц:** `JOIN copies/books/authors`, `ORDER BY title, copy_id`, `LIMIT 10`.
2. **Поиск:** `ILIKE '%Книга №1%'` + `status = 'available'`; второй набор `'%Нет такой книги%'` даёт 0 строк.
3. **Операции/карточка:** `CASE` («На руках» / «Возвращён»), `IS NULL`, `COALESCE(returned_at::text, 'не возвращён')`, расчёт `days_out` до `2024-12-31` для открытых выдач.

Для страницы в ДЗ 7 выбран запрос 1 (список экземпляров).

---

## ДЗ 4 — SQL-отчёты и работа с датами

Файл: `reports.sql`.

1. **Итоги за период:** `DATE_TRUNC('month', created_at)`, `GROUP BY`, `HAVING COUNT(*) >= 3`, период `>= 2024-11-01` и `< 2025-01-01`.
2. **Сроки и просрочки:** контрольная дата `2024-12-31`, расчёт просрочки через `CASE` и подзапрос `AVG`.
3. **Лента событий:** `UNION ALL` выдач и возвратов с одинаковым набором столбцов.

Для страницы в ДЗ 7 выбран отчёт 3 (лента событий) / или отчёт 1.

---

## ДЗ 5 — Операция в транзакции

Файл: `transaction.sql`.

- **Сценарий А:** `BEGIN` → `INSERT INTO bookings` (получен `booking_id = 34`) → `INSERT INTO booking_items` (item_id 49, 50, copy_id 1 и 2) → `UPDATE copies SET status = 'booked' WHERE copy_id IN (1, 2)` → `COMMIT`. Все изменения сохранены.
- **Сценарий Б:** `BEGIN` → `INSERT INTO bookings` → `INSERT INTO booking_items` с `copy_id = 9999` → ошибка `violates foreign key constraint "booking_items_copy_id_fkey"` → `ROLLBACK`. После отката новых броней и позиций нет, `copies` 3 и 4 остались `available`.

---

## ДЗ 6 — Импорт CSV, экспорт отчёта и проверка индекса

### 1. Импорт новых записей в `books`
- Файл: `new_books.csv` (5 строк).
- До загрузки: `COUNT(*) FROM books` → **30**.
- После загрузки: **35**.
- Ошибочный файл: `new_books_bad.csv` (`author_id = 999`).
- Ошибка PostgreSQL:
  ```
  ERROR: insert or update on table "books" violates foreign key constraint "books_author_id_fkey"
  DETAIL: Key (author_id)=(999) is not present in table "authors".
  ```
- Число записей осталось **35**.

### 2. Экспорт отчёта
- Результат Отчёта 1 из ДЗ 4 сохранён в `report_1.csv`.
- Столбцы: `employee, month, bookings_count`.
- Данные совпадают с SQL-выводом.

### 3. Сравнение планов EXPLAIN ANALYZE
Добавлено 100 000 строк в `bookings`, выполнено `ANALYZE bookings;`.

**Широкий диапазон (2024-11-01 – 2025-01-01):**
- До и после индекса: `Seq Scan on bookings`, `Execution Time: ~18 ms`.
- Причина: читается почти вся таблица, Seq Scan дешевле.

**Узкий диапазон (2024-11-01 – 2024-11-08):**
- После `CREATE INDEX idx_bookings_created_at ON bookings(created_at);`:
  - `Index Scan using idx_bookings_created_at on bookings`
  - `Planning Time: 0.382 ms`, `Execution Time: 10.722 ms`.

**Вывод:** индекс помогает при выборке небольшой доли строк по дате; для широкого диапазона PostgreSQL оставляет Seq Scan.
