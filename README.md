# git-final-project
Итоговый проект: Книгообмен (PostgreSQL + HTML/CSS/JS)

# Итоговый проект: Книгообмен

## ДЗ 1 — Идея сервиса и проектирование БД

### 1. Направление и сервис
- **Направление:** Каталог и обмен
- **Название сервиса:** «Книгообмен»
- **Сотрудник:** Библиотекарь (сотрудник пункта обмена)
- **Задача сотрудника:** находить клиента, проверять доступность экземпляров книги и оформлять бронь/выдачу на его имя.

### 2. Сценарий работы (от начала до конца)
1. Библиотекарь вводит в поиск название книги или имя автора.
2. Система показывает список книг и статус их экземпляров: «Доступна», «Забронирована», «На выдаче», «В ремонте».
3. Библиотекарь находит карточку клиента по ФИО или телефону.
4. Библиотекарь выбирает один или несколько доступных экземпляров и нажимает «Оформить бронь».
5. В базе данных создаётся запись в таблице `bookings` (бронь) и связанные записи в `booking_items` (позиции брони — конкретные экземпляры).
6. У выбранных экземпляров в таблице `copies` меняется статус на «Забронирована» или «На выдаче».
7. При возврате экземпляров библиотекарь отмечает дату возврата в `booking_items`, а статус экземпляра снова становится «Доступна».

### 3. Правила данных
- Одна бронь может включать несколько экземпляров книг (связь M:N через таблицу `booking_items`).
- Один экземпляр книги может участвовать в разных бронях в разное время.
- Экземпляр в статусе «На выдаче» или «Забронирована» нельзя забронировать повторно, пока он не возвращён.
- Дата возврата (`returned_at`) может быть `NULL`, если книга ещё не возвращена.
- Дата брони (`created_at`) и плановая дата возврата (`due_date`) обязательны.
- Телефон клиента уникален.

### 4. Вопрос для будущего отчёта
**Какие выдачи просрочены на выбранную дату?**  
(То есть брони, у которых `due_date` меньше выбранной даты, а `returned_at` ещё `NULL`.)

### 5. Проектирование базы данных (7 таблиц)

#### Таблица `authors` — авторы книг
| Поле | Тип | Ключ / Ограничение | Обязательное | Описание |
|---|---|---|---|---|
| author_id | SERIAL | PRIMARY KEY | Да | Идентификатор автора |
| full_name | VARCHAR(150) | NOT NULL | Да | ФИО автора |

#### Таблица `books` — книги (каталог)
| Поле | Тип | Ключ / Ограничение | Обязательное | Описание |
|---|---|---|---|---|
| book_id | SERIAL | PRIMARY KEY | Да | Идентификатор книги |
| author_id | INT | FOREIGN KEY → authors(author_id) | Да | Автор книги |
| title | VARCHAR(200) | NOT NULL | Да | Название книги |
| genre | VARCHAR(80) | — | Нет (NULL допустим) | Жанр |

#### Таблица `copies` — экземпляры книг
| Поле | Тип | Ключ / Ограничение | Обязательное | Описание |
|---|---|---|---|---|
| copy_id | SERIAL | PRIMARY KEY | Да | Идентификатор экземпляра |
| book_id | INT | FOREIGN KEY → books(book_id) | Да | К какой книге относится |
| condition | VARCHAR(30) | NOT NULL DEFAULT 'хорошее' | Да | Состояние экземпляра |
| status | VARCHAR(20) | NOT NULL, CHECK (status IN ('available','booked','issued','repair')) | Да | Статус экземпляра |

#### Таблица `clients` — клиенты
| Поле | Тип | Ключ / Ограничение | Обязательное | Описание |
|---|---|---|---|---|
| client_id | SERIAL | PRIMARY KEY | Да | Идентификатор клиента |
| full_name | VARCHAR(150) | NOT NULL | Да | ФИО клиента |
| phone | VARCHAR(30) | UNIQUE | Нет | Телефон |

#### Таблица `employees` — сотрудники
| Поле | Тип | Ключ / Ограничение | Обязательное | Описание |
|---|---|---|---|---|
| employee_id | SERIAL | PRIMARY KEY | Да | Идентификатор сотрудника |
| full_name | VARCHAR(150) | NOT NULL | Да | ФИО сотрудника |
| role | VARCHAR(50) | NOT NULL | Да | Должность |

#### Таблица `bookings` — брони (шапка операции)
| Поле | Тип | Ключ / Ограничение | Обязательное | Описание |
|---|---|---|---|---|
| booking_id | SERIAL | PRIMARY KEY | Да | Идентификатор брони |
| client_id | INT | FOREIGN KEY → clients(client_id) | Да | Кто бронирует |
| employee_id | INT | FOREIGN KEY → employees(employee_id) | Да | Кто оформил |
| created_at | DATE | NOT NULL DEFAULT CURRENT_DATE | Да | Дата оформления |
| due_date | DATE | NOT NULL | Да | Плановая дата возврата |

#### Таблица `booking_items` — позиции брони (связующая)
| Поле | Тип | Ключ / Ограничение | Обязательное | Описание |
|---|---|---|---|---|
| item_id | SERIAL | PRIMARY KEY | Да | Идентификатор позиции |
| booking_id | INT | FOREIGN KEY → bookings(booking_id) ON DELETE CASCADE | Да | Бронь |
| copy_id | INT | FOREIGN KEY → copies(copy_id) | Да | Экземпляр |
| returned_at | DATE | — | Нет (NULL допустим) | Фактическая дата возврата |

### 6. Связи между таблицами
- `authors` 1:N `books` — один автор может написать много книг; связь по `books.author_id = authors.author_id`.
- `books` 1:N `copies` — одна книга может иметь много экземпляров; связь по `copies.book_id = books.book_id`.
- `clients` 1:N `bookings` — один клиент может иметь много броней; связь по `bookings.client_id = clients.client_id`.
- `employees` 1:N `bookings` — один сотрудник может оформить много броней; связь по `bookings.employee_id = employees.employee_id`.
- `bookings` 1:N `booking_items` — одна бронь содержит много позиций; связь по `booking_items.booking_id = bookings.booking_id`.
- `copies` 1:N `booking_items` — один экземпляр может встречаться в разных бронях; связь по `booking_items.copy_id = copies.copy_id`.
- **Связь M:N:** `bookings` ↔ `copies` реализована через связующую таблицу `booking_items`.

### 7. Пример нормализации
Данные об авторах вынесены в отдельную таблицу `authors`, чтобы не дублировать ФИО автора в каждой книге. Если бы автор был записан прямо в `books`, при изменении написания ФИО пришлось бы менять много строк, а также возникала бы аномалия вставки/удаления.  
Аналогично экземпляры книг вынесены в `copies`, потому что одна и та же книга может иметь несколько физических копий с разным состоянием и статусом.  
Позиции брони вынесены в `booking_items`, так как одна бронь может включать несколько экземпляров (M:N).


---

## ДЗ 2 — Создание таблиц и наполнение БД

### 1. ER-диаграмма фактической схемы (Mermaid)

```mermaid
erDiagram
    AUTHORS ||--o{ BOOKS : "пишет (1:N)"
    BOOKS ||--o{ COPIES : "имеет экземпляры (1:N)"
    CLIENTS ||--o{ BOOKINGS : "оформляет (1:N)"
    EMPLOYEES ||--o{ BOOKINGS : "создаёт (1:N)"
    BOOKINGS ||--o{ BOOKING_ITEMS : "содержит (1:N)"
    COPIES ||--o{ BOOKING_ITEMS : "входит в (1:N)"

    AUTHORS {
        int author_id PK
        varchar full_name
    }
    BOOKS {
        int book_id PK
        int author_id FK
        varchar title
        varchar genre
    }
    COPIES {
        int copy_id PK
        int book_id FK
        varchar condition
        varchar status
    }
    CLIENTS {
        int client_id PK
        varchar full_name
        varchar phone
    }
    EMPLOYEES {
        int employee_id PK
        varchar full_name
        varchar role
    }
    BOOKINGS {
        int booking_id PK
        int client_id FK
        int employee_id FK
        date created_at
        date due_date
    }
    BOOKING_ITEMS {
        int item_id PK
        int booking_id FK
        int copy_id FK
        date returned_at
    }
```

### 2. Количество строк в таблицах после запуска seed.sql

| Таблица | Фактическое число строк |
|---|---:|
| authors | 25 |
| books | 30 |
| copies | 40 |
| clients | 25 |
| employees | 10 |
| bookings | 30 |
| booking_items | 45 |

### 3. Выполненные проверки ограничений

1. **Внешний ключ (FK):** попытка вставить `booking_items` с несуществующим `copy_id = 9999` отклонена ошибкой `violates foreign key constraint "booking_items_copy_id_fkey"`.
2. **UNIQUE:** попытка вставить клиента с существующим телефоном `+79990000001` отклонена ошибкой `duplicate key value violates unique constraint "clients_phone_key"`.
3. **CHECK:** попытка установить статус `'lost'` для экземпляра отклонена ошибкой `violates check constraint "copies_status_check"`.

### 4. Особые случаи в данных
- **NULL:** в `booking_items.returned_at` есть строки с `NULL` — открытые выдачи без даты возврата.
- **Запись без связанных операций:** экземпляр с `copy_id = 40` не участвует ни в одной позиции брони.
- **Границы периода:** есть бронь/позиция от `2024-11-01` и ровно `2024-12-01`.
- **Разные итоги по группам:** у сотрудников разное число оформленных броней.
