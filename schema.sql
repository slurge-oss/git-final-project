DROP TABLE IF EXISTS booking_items, bookings, copies, books, authors, clients, employees CASCADE;

CREATE TABLE authors (
    author_id SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL
);

CREATE TABLE books (
    book_id SERIAL PRIMARY KEY,
    author_id INT NOT NULL REFERENCES authors(author_id),
    title VARCHAR(200) NOT NULL,
    genre VARCHAR(80)
);

CREATE TABLE copies (
    copy_id SERIAL PRIMARY KEY,
    book_id INT NOT NULL REFERENCES books(book_id),
    condition VARCHAR(30) NOT NULL DEFAULT 'хорошее',
    status VARCHAR(20) NOT NULL DEFAULT 'available'
        CHECK (status IN ('available', 'booked', 'issued', 'repair'))
);

CREATE TABLE clients (
    client_id SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(30) UNIQUE
);

CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    role VARCHAR(50) NOT NULL
);

CREATE TABLE bookings (
    booking_id SERIAL PRIMARY KEY,
    client_id INT NOT NULL REFERENCES clients(client_id),
    employee_id INT NOT NULL REFERENCES employees(employee_id),
    created_at DATE NOT NULL DEFAULT CURRENT_DATE,
    due_date DATE NOT NULL,
    CHECK (due_date >= created_at)
);

CREATE TABLE booking_items (
    item_id SERIAL PRIMARY KEY,
    booking_id INT NOT NULL REFERENCES bookings(booking_id) ON DELETE CASCADE,
    copy_id INT NOT NULL REFERENCES copies(copy_id),
    issued_at DATE NULL,
    returned_at DATE NULL,
    cancelled_at DATE NULL,
    UNIQUE (booking_id, copy_id)
);

CREATE UNIQUE INDEX idx_active_copy
ON booking_items (copy_id)
WHERE returned_at IS NULL AND cancelled_at IS NULL;
