USE pandemic;

SELECT
    c.country_id,
    c.Entity,
    c.Code,
    AVG(n.Number_rabies) AS avg_rabies,
    MIN(n.Number_rabies) AS min_rabies,
    MAX(n.Number_rabies) AS max_rabies,
    SUM(n.Number_rabies) AS sum_rabies
FROM infectious_cases_normalized n
JOIN countries c ON c.country_id = n.country_id
WHERE n.Number_rabies IS NOT NULL
GROUP BY c.country_id, c.Entity, c.Code
ORDER BY avg_rabies DESC
LIMIT 10;
