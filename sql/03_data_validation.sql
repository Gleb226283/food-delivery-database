-- 03_data_validation.sql
-- Проверка структуры и тестовых данных БД службы доставки еды.
-- Запускать после выполнения 01_create_tables.sql и 02_insert_test_data.sql
-- в тестовой базе данных.

-- 1. Фактическое количество записей во всех 16 таблицах.
-- Сравнить результат с ожидаемыми значениями в комментариях ниже.
SELECT 'клиент' AS таблица, COUNT(*) AS записей FROM public.клиент
UNION ALL SELECT 'ресторан', COUNT(*) FROM public.ресторан
UNION ALL SELECT 'курьер', COUNT(*) FROM public.курьер
UNION ALL SELECT 'меню', COUNT(*) FROM public.меню
UNION ALL SELECT 'заказ', COUNT(*) FROM public."заказ"
UNION ALL SELECT 'состав_заказа', COUNT(*) FROM public.состав_заказа
UNION ALL SELECT 'история_статусов', COUNT(*) FROM public.история_статусов
UNION ALL SELECT 'история_цен', COUNT(*) FROM public.история_цен
UNION ALL SELECT 'назначение_курьера', COUNT(*) FROM public.назначение_курьера
UNION ALL SELECT 'район_доставки', COUNT(*) FROM public.район_доставки
UNION ALL SELECT 'тип_кухни', COUNT(*) FROM public.тип_кухни
UNION ALL SELECT 'категория_блюда', COUNT(*) FROM public.категория_блюда
UNION ALL SELECT 'тип_транспорта', COUNT(*) FROM public.тип_транспорта
UNION ALL SELECT 'статус_заказа', COUNT(*) FROM public.статус_заказа
UNION ALL SELECT 'единица_измерения', COUNT(*) FROM public.единица_измерения
UNION ALL SELECT 'тип_оплаты', COUNT(*) FROM public.тип_оплаты
ORDER BY таблица;

-- Ожидаемые количества:
-- клиент 5; ресторан 4; курьер 4; меню 12; заказ 8;
-- состав_заказа 14; история_статусов 21; история_цен 16;
-- назначение_курьера 6; район_доставки 4; тип_кухни 5;
-- категория_блюда 5; тип_транспорта 4; статус_заказа 6;
-- единица_измерения 4; тип_оплаты 3.

-- 2. Проверка связей заказов с клиентами, ресторанами и статусами.
-- При корректных связях все четыре значения должны быть равны 8.
SELECT
    COUNT(*) AS всего_заказов,
    COUNT(р.id_ресторана) AS найдено_ресторанов,
    COUNT(к.id_клиента) AS найдено_клиентов,
    COUNT(с.id_статуса) AS найдено_статусов
FROM public."заказ" з
LEFT JOIN public.ресторан р
    ON з.id_ресторана = р.id_ресторана
LEFT JOIN public.клиент к
    ON з.id_клиента = к.id_клиента
LEFT JOIN public.статус_заказа с
    ON з.id_статуса = с.id_статуса;

-- 3. Проверка соответствия текущего статуса заказа последней записи истории.
-- Корректный результат: запрос не возвращает строк.
WITH последние_статусы AS (
    SELECT DISTINCT ON (id_заказа)
        id_заказа,
        id_статуса
    FROM public.история_статусов
    ORDER BY id_заказа, время_изменения DESC, id_истории DESC
)
SELECT
    з.id_заказа,
    з.id_статуса AS текущий_статус,
    пс.id_статуса AS последний_статус_в_истории
FROM public."заказ" з
JOIN последние_статусы пс
    ON пс.id_заказа = з.id_заказа
WHERE з.id_статуса <> пс.id_статуса;

-- 4. Проверка соответствия текущей цены блюда последней записи истории цен.
-- Корректный результат: запрос не возвращает строк.
WITH последние_цены AS (
    SELECT DISTINCT ON (id_блюда)
        id_блюда,
        цена
    FROM public.история_цен
    ORDER BY id_блюда, дата_начала_действия DESC
)
SELECT
    м.id_блюда,
    м.название_блюда,
    м.цена AS текущая_цена,
    пц.цена AS последняя_цена_в_истории
FROM public.меню м
JOIN последние_цены пц
    ON пц.id_блюда = м.id_блюда
WHERE м.цена <> пц.цена;

-- 5. Проверка наличия внешних ключей в схеме public.
-- Для данной структуры ожидается 21 внешний ключ.
SELECT COUNT(*) AS количество_внешних_ключей
FROM information_schema.table_constraints
WHERE constraint_schema = 'public'
  AND constraint_type = 'FOREIGN KEY';

-- 6. Проверка наличия первичных ключей в схеме public.
-- Для 16 таблиц ожидается 16 первичных ключей.
SELECT COUNT(*) AS количество_первичных_ключей
FROM information_schema.table_constraints
WHERE constraint_schema = 'public'
  AND constraint_type = 'PRIMARY KEY';
