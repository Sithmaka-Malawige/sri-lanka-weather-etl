-- 1. Latest readings with unit conversion and labels
SELECT
    city,
    time,
    temperature_2m        AS temp_c,
    relative_humidity_2m  AS humidity_pct,
    ROUND(wind_speed_10m / 3.6, 2) AS wind_ms,
    CASE
        WHEN temperature_2m >= 30 THEN 'Hot'
        WHEN temperature_2m >= 25 THEN 'Warm'
        ELSE 'Cool'
    END AS feel
FROM weather_current
ORDER BY time DESC;

-- 2. Summary per city
SELECT
    city,
    COUNT(*)                      AS readings,
    ROUND(AVG(temperature_2m), 1) AS avg_temp_c,
    MAX(temperature_2m)           AS max_temp_c,
    MIN(time)                     AS first_reading,
    MAX(time)                     AS last_reading
FROM weather_current
GROUP BY city
ORDER BY avg_temp_c DESC;