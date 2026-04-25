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