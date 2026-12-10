-- 1. Номера выпускающих кафедр,
--    в названии которых встречается слово «математика».
SELECT department_id,
       department_name
FROM departments
WHERE is_graduating = TRUE
  AND department_name ILIKE '%математ%';


-- 2. Преподаватели 15-й кафедры,
--    у которых отсутствует контактный телефон.
SELECT teacher_id,
       last_name,
       first_name,
       patronymic,
       phone
FROM teachers
WHERE department_id = 15
  AND NULLIF(BTRIM(phone), '') IS NULL;


-- 3. Создание таблицы с данными задания № 1
--    и фамилиями преподавателей этих кафедр.
DROP TABLE IF EXISTS lab2_variant_13;

CREATE TABLE lab2_variant_13 AS
SELECT d.department_id,
       d.faculty_id,
       d.department_name,
       d.is_graduating,
       t.teacher_id,
       t.last_name,
       t.first_name,
       t.patronymic
FROM departments AS d
LEFT JOIN teachers AS t
       ON t.department_id = d.department_id
WHERE d.is_graduating = TRUE
  AND d.department_name ILIKE '%математ%';


-- 4. Добавление преподавателей,
--    у которых фамилия, имя и отчество начинаются с одной буквы.
INSERT INTO lab2_variant_13
    (department_id, faculty_id, department_name, is_graduating,
     teacher_id, last_name, first_name, patronymic)
SELECT d.department_id,
       d.faculty_id,
       d.department_name,
       d.is_graduating,
       t.teacher_id,
       t.last_name,
       t.first_name,
       t.patronymic
FROM teachers AS t
JOIN departments AS d
     ON d.department_id = t.department_id
WHERE t.patronymic IS NOT NULL
  AND LEFT(LOWER(t.last_name), 1)
      = LEFT(LOWER(t.first_name), 1)
  AND LEFT(LOWER(t.first_name), 1)
      = LEFT(LOWER(t.patronymic), 1)
  AND NOT EXISTS (
      SELECT 1
      FROM lab2_variant_13 AS x
      WHERE x.teacher_id = t.teacher_id
  );


-- 5. В созданной таблице кафедры с чётными номерами
--    переименовываются.
UPDATE lab2_variant_13
SET department_name = 'Прикладная математика и информатика'
WHERE department_id % 2 = 0
RETURNING department_id, department_name;


-- 6. Удаление записей, где название кафедры
--    содержит больше четырёх слов.
DELETE FROM lab2_variant_13
WHERE cardinality(
          regexp_split_to_array(
              regexp_replace(BTRIM(department_name), '\s+', ' ', 'g'),
              ' '
          )
      ) > 4
RETURNING department_id, department_name;


-- 7. Количество преподавателей,
--    работающих на выпускающих кафедрах каждого факультета.
SELECT f.faculty_id,
       f.faculty_name,
       COUNT(t.teacher_id) AS teacher_count
FROM faculties AS f
JOIN departments AS d
     ON d.faculty_id = f.faculty_id
LEFT JOIN teachers AS t
     ON t.department_id = d.department_id
WHERE d.is_graduating = TRUE
GROUP BY f.faculty_id, f.faculty_name
ORDER BY f.faculty_id;