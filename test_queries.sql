-- LSU-VET Database Management Project
-- Database Test Queries
--
-- Purpose: Test relationships, data retrieval,
-- aggregation, and financial data consistency.
--
-- These queries are read-only and do not modify
-- the original database.

-- Query 1: Retrieve all pets and their owners
SELECT c.client_id,
       c.first_name,
       c.last_name,
       p.pet_id,
       p.name AS pet_name,
       p.species,
       p.breed
FROM client c
JOIN pet p ON c.client_id = p.client_id
ORDER BY c.client_id, p.pet_id;

-- Query 2: Retrieve completed appointments and medical history
SELECT a.appt_id,
       p.name AS pet_name,
       c.first_name || ' ' || c.last_name AS owner_name,
       s.first_name || ' ' || s.last_name AS veterinarian,
       a.appt_datetime,
       a.reason,
       a.diagnosis,
       a.exam_notes
FROM appointment a
JOIN pet p ON a.pet_id = p.pet_id
JOIN client c ON p.client_id = c.client_id
JOIN staff s ON a.staff_id = s.staff_id
WHERE a.status = 'Completed'
ORDER BY a.appt_id;

-- Query 3: Retrieve prescribed and administered medications
SELECT a.appt_id,
       p.name AS pet_name,
       m.name AS medication_name,
       'Prescribed' AS treatment_type,
       r.quantity AS quantity
FROM prescription r
JOIN medication m ON r.med_id = m.med_id
JOIN appointment a ON r.appt_id = a.appt_id
JOIN pet p ON a.pet_id = p.pet_id

UNION ALL

SELECT a.appt_id,
       p.name AS pet_name,
       m.name AS medication_name,
       'Administered' AS treatment_type,
       ad.quantity_given AS quantity
FROM administered ad
JOIN medication m ON ad.med_id = m.med_id
JOIN appointment a ON ad.appt_id = a.appt_id
JOIN pet p ON a.pet_id = p.pet_id

ORDER BY 1, 4;

-- Query 4: Calculate and verify outstanding invoice balances
SELECT i.invoice_id,
       c.first_name || ' ' || c.last_name AS owner_name,
       p.name AS pet_name,
       i.total AS invoice_total,
       COALESCE(SUM(pay.amount), 0) AS total_paid,
       i.balance_due AS stored_balance,
       ROUND(i.total - COALESCE(SUM(pay.amount), 0), 2)
           AS calculated_balance,
       CASE
           WHEN ROUND(i.total - COALESCE(SUM(pay.amount), 0), 2)
                = ROUND(i.balance_due, 2)
           THEN 'Correct'
           ELSE 'Incorrect'
       END AS balance_check
FROM invoice i
JOIN appointment a ON i.appt_id = a.appt_id
JOIN pet p ON a.pet_id = p.pet_id
JOIN client c ON p.client_id = c.client_id
LEFT JOIN payment pay ON i.invoice_id = pay.invoice_id
GROUP BY i.invoice_id, c.first_name, c.last_name,
         p.name, i.total, i.balance_due
HAVING calculated_balance > 0
       OR balance_check = 'Incorrect'
ORDER BY i.invoice_id;

-- Query 5: Calculate appointment statistics for each veterinarian
SELECT s.staff_id,
       s.first_name,
       s.last_name,
       COUNT(a.appt_id) AS total_appointments,
       SUM(CASE
               WHEN a.status = 'Completed' THEN 1
               ELSE 0
           END) AS completed_appointments,
       SUM(CASE
               WHEN a.status = 'Incomplete' THEN 1
               ELSE 0
           END) AS incomplete_appointments
FROM staff s
LEFT JOIN appointment a ON s.staff_id = a.staff_id
WHERE s.role = 'Veterinarian'
GROUP BY s.staff_id, s.first_name, s.last_name
ORDER BY total_appointments DESC, s.staff_id;