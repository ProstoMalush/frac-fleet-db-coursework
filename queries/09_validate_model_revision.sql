-- Контрольная проверка ревизии модели frac_core после переименования FK
-- Выполнять после DDL + ddl/07_rename_fk_columns_and_precision.sql.
-- Запросы только читают каталог PostgreSQL и не изменяют данные.

-- 1. Внешние ключи должны оканчиваться на _fk.
SELECT
    table_name,
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'frac_core'
  AND right(column_name, 3) = '_fk'
ORDER BY table_name, ordinal_position;

-- 2. Список всех ограничений основной схемы с определениями.
SELECT
    c.conrelid::regclass AS table_name,
    c.conname AS constraint_name,
    CASE c.contype
        WHEN 'p' THEN 'PRIMARY KEY'
        WHEN 'f' THEN 'FOREIGN KEY'
        WHEN 'u' THEN 'UNIQUE'
        WHEN 'c' THEN 'CHECK'
        WHEN 'x' THEN 'EXCLUDE'
        ELSE c.contype::text
    END AS constraint_type,
    pg_get_constraintdef(c.oid) AS definition
FROM pg_constraint AS c
WHERE c.connamespace = 'frac_core'::regnamespace
ORDER BY c.conrelid::regclass::text, c.contype, c.conname;

-- 3. Контроль выбранных типов NUMERIC и их precision/scale.
SELECT
    table_name,
    column_name,
    numeric_precision,
    numeric_scale
FROM information_schema.columns
WHERE table_schema = 'frac_core'
  AND data_type = 'numeric'
ORDER BY table_name, ordinal_position;

-- 4. Число строк в ключевых крупных таблицах.
SELECT 'well_repair' AS table_name, COUNT(*) AS rows_count
FROM frac_core.well_repair
UNION ALL
SELECT 'repair_stage', COUNT(*)
FROM frac_core.repair_stage
UNION ALL
SELECT 'telemetry_measurement', COUNT(*)
FROM frac_core.telemetry_measurement
ORDER BY table_name;
