Выбрать номера выпускающих кафедр, в названии которых встречается слово 
«математика». 
SELECT depatment_id,
       department_name
FROM kafes
WHERE id_graduating = TRUE
  AND department_name ILIKE '%математ%';


Выбрать всех преподавателей, работающих на 15 кафедре, у которых отсутствует 
контактный телефон. 
SELECT teacher_id,
       surname,
       first_name,
       patronymic,
       contact_phone
FROM teachers
WHERE department_id = 15
  AND NULLIF(BTRIM(contact_phone), '') IS NULL;


Создать таблицу, содержащую данные 1 запроса и фамилии преподавателей, 
работающих на данных кафедрах. 
DROP TABLE IF EXISTS lab2_variant_13;

CREATE TABLE lab2_variant_13 AS
SELECT d.depatment_id AS department_id,
       d.faculty_id,
       d.department_name,
       d.id_graduating,
       t.teacher_id,
       t.surname,
       t.first_name,
       t.patronymic
FROM kafes AS d
LEFT JOIN teachers AS t
       ON t.department_id = d.depatment_id
WHERE d.id_graduating = TRUE
  AND d.department_name ILIKE '%математ%';


В созданную таблицу добавить преподавателей, у которых фамилия, имя и отчество 
начинаются на одну букву. 
INSERT INTO lab2_variant_13
    (department_id, faculty_id, department_name, id_graduating,
     teacher_id, surname, first_name, patronymic)
SELECT d.depatment_id,
       d.faculty_id,
       d.department_name,
       d.id_graduating,
       t.teacher_id,
       t.surname,
       t.first_name,
       t.patronymic
FROM teachers AS t
JOIN kafes AS d
     ON d.depatment_id = t.department_id
WHERE t.patronymic IS NOT NULL
  AND LEFT(LOWER(t.surname), 1)
      = LEFT(LOWER(t.first_name), 1)
  AND LEFT(LOWER(t.first_name), 1)
      = LEFT(LOWER(t.patronymic), 1)
  AND NOT EXISTS (
      SELECT 1
      FROM lab2_variant_13 AS x
      WHERE x.teacher_id = t.teacher_id
  );


В созданной таблице все кафедры с четными номерами назвать «прикладная 
математика и информатика». 
UPDATE lab2_variant_13
SET department_name = 'Прикладная математика и информатика'
WHERE department_id % 2 = 0
RETURNING department_id, department_name;


Удалить из созданной таблицы все кафедры, название которых содержит больше 
четырех слов. 
DELETE FROM lab2_variant_13
WHERE cardinality(
          regexp_split_to_array(
              regexp_replace(BTRIM(department_name), '\s+', ' ', 'g'),
              ' '
          )
      ) > 4
RETURNING department_id, department_name;


Посчитать сколько преподавателей работает на выпускающих кафедрах каждого 
факультета. 
SELECT d.faculty_id,
       'Факультет № ' || d.faculty_id AS faculty_name,
       STRING_AGG(DISTINCT d.department_name, ', ') AS departments,
       COUNT(t.teacher_id) AS teacher_count
FROM kafes AS d
LEFT JOIN teachers AS t
       ON t.department_id = d.depatment_id
WHERE d.id_graduating = TRUE
GROUP BY d.faculty_id
ORDER BY d.faculty_id;
