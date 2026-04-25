USE pandemic;

SELECT
    Year,
    DATE(CONCAT(Year, '-01-01'))                                  AS year_start_date,
    CURDATE()                                                     AS today_date,
    TIMESTAMPDIFF(YEAR, DATE(CONCAT(Year, '-01-01')), CURDATE())  AS years_diff,
    n.*
FROM infectious_cases_normalized n;