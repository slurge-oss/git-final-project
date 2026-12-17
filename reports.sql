SELECT
    e.full_name AS employee,
    DATE_TRUNC('month', b.created_at)::date AS month,
    COUNT(*) AS bookings_count
FROM bookings b
JOIN employees e ON e.employee_id = b.employee_id
WHERE b.created_at >= DATE '2024-11-01'
  AND b.created_at < DATE '2025-01-01'
GROUP BY e.full_name, DATE_TRUNC('month', b.created_at)
HAVING COUNT(*) >= 3
ORDER BY month, bookings_count DESC, employee;

SELECT
    b.booking_id,
    e.full_name AS employee,
    b.created_at,
    b.due_date,
    bi.returned_at,
    CASE
        WHEN bi.returned_at IS NULL THEN (DATE '2024-12-31' - b.due_date)
        ELSE (bi.returned_at - b.due_date)
    END AS delay_days
FROM bookings b
JOIN booking_items bi ON bi.booking_id = b.booking_id
JOIN employees e ON e.employee_id = b.employee_id
WHERE b.created_at < DATE '2024-12-31'
  AND (
      CASE
          WHEN bi.returned_at IS NULL THEN (DATE '2024-12-31' - b.due_date)
          ELSE (bi.returned_at - b.due_date)
      END
  ) > (
      SELECT AVG(
          CASE
              WHEN bi2.returned_at IS NULL THEN (DATE '2024-12-31' - b2.due_date)
              ELSE (bi2.returned_at - b2.due_date)
          END
      )
      FROM bookings b2
      JOIN booking_items bi2 ON bi2.booking_id = b2.booking_id
      WHERE b2.created_at < DATE '2024-12-31'
  )
ORDER BY delay_days DESC, b.booking_id;

SELECT
    b.created_at AS event_date,
    'выдача' AS event_type,
    bi.copy_id
FROM bookings b
JOIN booking_items bi ON bi.booking_id = b.booking_id
UNION ALL
SELECT
    bi.returned_at AS event_date,
    'возврат' AS event_type,
    bi.copy_id
FROM booking_items bi
WHERE bi.returned_at IS NOT NULL
ORDER BY event_date, event_type, copy_id;
