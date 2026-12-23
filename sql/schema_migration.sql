-- =====================================================
-- schema_migration.sql
-- Purpose : Fix weather_current schema (v1 -> v2)
--           Add primary key, NOT NULL, proper data types,
--           CHECK constraints, and loaded_at audit column.
-- Date    : 2026-12-23
-- =====================================================

USE weather_db;

-- 1) Backup the original table
CREATE TABLE weather_current_backup AS
SELECT * FROM weather_current;

-- 2) Create the new table with a proper schema
CREATE TABLE weather_current_v2 (
    city                 VARCHAR(50)  NOT NULL,
    time                 DATETIME     NOT NULL,
    interval_sec         INT,
    temperature_2m       DOUBLE,
    relative_humidity_2m TINYINT UNSIGNED,
    wind_speed_10m       DOUBLE,
    rain                 DOUBLE,
    timezone             VARCHAR(50)  NOT NULL DEFAULT 'Asia/Colombo',
    loaded_at            TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (city, time),
    CONSTRAINT chk_humidity CHECK (relative_humidity_2m BETWEEN 0 AND 100),
    CONSTRAINT chk_rain     CHECK (rain >= 0)
);

-- 3) Copy data (renames `interval` -> interval_sec)
INSERT INTO weather_current_v2
    (city, time, interval_sec, temperature_2m,
     relative_humidity_2m, wind_speed_10m, rain, timezone)
SELECT city, time, `interval`, temperature_2m,
       relative_humidity_2m, wind_speed_10m, rain,
       COALESCE(timezone, 'Asia/Colombo')
FROM weather_current;

-- 4) Verify row counts match before swapping
SELECT (SELECT COUNT(*) FROM weather_current)    AS old_rows,
       (SELECT COUNT(*) FROM weather_current_v2) AS new_rows;

-- 5) Atomic swap
RENAME TABLE
    weather_current    TO weather_current_old,
    weather_current_v2 TO weather_current;

-- 6) Confirm primary key
SHOW KEYS FROM weather_current WHERE Key_name = 'PRIMARY';

-- =====================================================
-- Negative tests (both MUST fail)
-- =====================================================

-- Expected: Error 1062 Duplicate entry for key PRIMARY
-- INSERT INTO weather_current (city, time, temperature_2m)
-- VALUES ('Colombo', '2026-12-23 02:15:00', 99.9);

-- Expected: Error 3819 Check constraint 'chk_humidity' is violated
-- INSERT INTO weather_current (city, time, relative_humidity_2m)
-- VALUES ('Test City', '2026-12-23 03:00:00', 150);