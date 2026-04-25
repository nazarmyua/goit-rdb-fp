## 1. Імпорт таблиці infectious_cases

[p1.sql](p1.sql)

```sql
CREATE SCHEMA IF NOT EXISTS pandemic;

USE pandemic;

SELECT *
FROM pandemic.infectious_cases
LIMIT 10;
```

![Результат](p1_1.png)

## 2. Нормалізація даних у таблиці infectious_cases

[p2.sql](p2.sql)

```sql
USE pandemic;

DROP TABLE IF EXISTS infectious_cases_normalized;
DROP TABLE IF EXISTS countries;

CREATE TABLE countries (
    country_id INT AUTO_INCREMENT PRIMARY KEY,
    Entity     VARCHAR(100) NOT NULL,
    Code       VARCHAR(10)  NULL,
    UNIQUE KEY uq_countries_entity (Entity)
);

INSERT INTO countries (Entity, Code)
SELECT DISTINCT Entity, Code
FROM infectious_cases;

CREATE TABLE infectious_cases_normalized (
    case_id              INT AUTO_INCREMENT PRIMARY KEY,
    country_id           INT            NOT NULL,
    Year                 INT            NOT NULL,
    Number_yaws          INT            NULL,
    polio_cases          INT            NULL,
    cases_guinea_worm    INT            NULL,
    Number_rabies        DECIMAL(25,12) NULL,
    Number_malaria       DECIMAL(25,12) NULL,
    Number_hiv           DECIMAL(25,12) NULL,
    Number_tuberculosis  DECIMAL(25,12) NULL,
    Number_smallpox      INT            NULL,
    Number_cholera_cases INT            NULL,
    CONSTRAINT fk_cases_country
        FOREIGN KEY (country_id) REFERENCES countries(country_id),
    UNIQUE KEY uq_cases_country_year (country_id, Year),
    INDEX idx_cases_year (Year)
);

INSERT INTO infectious_cases_normalized (
    country_id, Year,
    Number_yaws, polio_cases, cases_guinea_worm,
    Number_rabies, Number_malaria, Number_hiv, Number_tuberculosis,
    Number_smallpox, Number_cholera_cases
)
SELECT
    c.country_id,
    i.Year,
    i.Number_yaws,
    i.polio_cases,
    i.cases_guinea_worm,
    i.Number_rabies,
    i.Number_malaria,
    i.Number_hiv,
    i.Number_tuberculosis,
    i.Number_smallpox,
    i.Number_cholera_cases
FROM infectious_cases i
JOIN countries c ON c.Entity = i.Entity;
```

![Результат](p2_1.png)

## 3. Агрегація статистики по Number_rabies

[p3.sql](p3.sql)

```sql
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
```

![Результат](p3.png)

## 4. Різниця років від початку року до сьогодні

[p4.sql](p4.sql)

```sql
USE pandemic;

SELECT
    Year,
    DATE(CONCAT(Year, '-01-01'))                                  AS year_start_date,
    CURDATE()                                                     AS today_date,
    TIMESTAMPDIFF(YEAR, DATE(CONCAT(Year, '-01-01')), CURDATE())  AS years_diff,
    n.*
FROM infectious_cases_normalized n;
```

![Результат](p4.png)

## 5. Функції для обчислення різниці років

[p5.sql](p5.sql)

```sql
USE pandemic;

DROP FUNCTION IF EXISTS diff_years;

DELIMITER $$

CREATE FUNCTION diff_years(in_year INT)
RETURNS INT
DETERMINISTIC
BEGIN
    RETURN TIMESTAMPDIFF(YEAR, DATE(CONCAT(in_year, '-01-01')), CURDATE());
END$$

DELIMITER ;
```

![Результат](p5.png)
