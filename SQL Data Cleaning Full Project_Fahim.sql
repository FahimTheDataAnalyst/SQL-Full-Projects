-- Data Cleaning

SELECT*
from layoffs;

-- 1. Remove any Duplicates
-- 2. Standardising the Data
-- 3. Null Values or Blank Values
-- 4. Remove any Columns

CREATE TABLE layoff_staging
LIKE layoffs;

SELECT*
from layoff_staging;

INSERT world_layoffs.layoff_staging
SELECT *
FROM world_layoffs.layoffs;

SELECT *,
row_number() OVER(
PARTITION BY company, industry, total_laid_off, percentage_laid_off,'date' ) AS row_num
from layoff_staging;


WITH duplicate_CTE AS
	(
    SELECT *,
row_number() OVER(
PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, date, stage, country, funds_raised_millions) AS row_num
from layoff_staging
    )
SELECT *
FROM duplicate_CTE
WHERE row_num >1 ;

SELECT*
FROM layoff_staging
WHERE company = 'elemy';


WITH duplicate_CTE AS
	(
    SELECT *,
row_number() OVER(
PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, date, stage, country, funds_raised_millions) AS row_num
from layoff_staging
    )
DELETE 
FROM duplicate_CTE
WHERE row_num >1 ;


CREATE TABLE `layoff_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


SELECT *
FROM world_layoffs.layoff_staging2;

INSERT INTO layoff_staging2
SELECT *,
row_number() OVER(
PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, date, stage, country, funds_raised_millions) AS row_num
from layoff_staging;

SELECT *
FROM world_layoffs.layoff_staging2
where row_num > 1;

SET SQL_SAFE_UPDATES = 0;     --  Temporarily disable safe update mode

DELETE FROM layoff_staging2
WHERE row_num > 1;

SET SQL_SAFE_UPDATES = 1;       -- enables (normal) safe update mode

SELECT *
FROM world_layoffs.layoff_staging2;

-- Standardising the Data

SELECT company, TRIM(company)
FROM layoff_staging2;

SET SQL_SAFE_UPDATES = 0;		--  Temporarily disable safe update mode

UPDATE layoff_staging2
SET company = TRIM(company);

SET SQL_SAFE_UPDATES = 1; 		-- enables (normal) safe update mode

SELECT DISTINCT industry
FROM layoff_staging2
ORDER BY 1;

SELECT *
FROM layoff_staging2
WHERE industry LIKE 'Crypto%';

UPDATE layoff_staging2
SET industry = 'Crypto' 
WHERE industry LIKE 'Crypto%';

SELECT DISTINCT Country
FROM layoff_staging2
ORDER BY 1;

UPDATE layoff_staging2
SET country = 'United States' 
WHERE country LIKE 'United States%';

SELECT DISTINCT Country, TRIM(TRAILING '.' FROM country)         --  An other way of removing unwanted character at the end of 'UNITED STATES' e.g. (.)
FROM layoff_staging2
ORDER BY 1;

UPDATE layoff_staging2
SET country = TRIM(TRAILING '.' FROM country)   
WHERE country LIKE 'United States%';


SELECT `date`,
STR_TO_DATE(`date`, '%m/%d/%Y')
FROM layoff_staging2;

UPDATE layoff_staging2
SET `date` =  STR_TO_DATE(`date`, '%m/%d/%Y');

ALTER TABLE layoff_staging2
MODIFY COLUMN `date` DATE;

-- Null Values or Blank Values

SELECT *
FROM layoff_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

SELECT *
FROM layoff_staging2
WHERE industry IS NULL 
OR industry ='';

SELECT *
FROM layoff_staging2
WHERE company = 'Airbnb';

SELECT *
FROM layoff_staging2  t1
JOIN layoff_staging2  t2 
ON t1.company = t2.company
WHERE (t1.industry IS NULL OR t2.industry ='') AND t2.industry IS NOT NULL;

UPDATE layoff_staging2
SET industry = NULL
WHERE industry='';

UPDATE layoff_staging2 t1
JOIN layoff_staging2  t2 
ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL 
AND t2.industry IS NOT NULL;

-- Remove any Columns

DELETE
FROM layoff_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

SELECT *
FROM layoff_staging2;

ALTER TABLE layoff_staging2
DROP COLUMN row_num;

-- THE END OF DATA CLEANNING PROJECT BY FAHIM