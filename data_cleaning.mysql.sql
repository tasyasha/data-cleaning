WITH cleaned_layoffs AS
    (SELECT
         -- standardizing data
         TRIM(company) AS company, #removing space at the end and begin
         location,
         COALESCE(industry, MAX(industry) OVER (PARTITION BY(company))) AS industry, #Fill NULL values in industry with the existing industry of the same company
         total_laid_off,
         percentage_laid_off,
         STR_TO_DATE(date, '%m/%d/%Y') AS date,
         stage,
         country,
         funds_raised_millions,
         ROW_NUMBER() OVER (
             PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, date, stage, country, funds_raised_millions
             ) AS row_num
    FROM layoffs)

SELECT company,
       location,
       industry,
       total_laid_off,
       percentage_laid_off,
       date,
       stage,
       country,
       funds_raised_millions
FROM cleaned_layoffs
WHERE row_num = 1 #removing duplicates
  -- Removing rows with missing values in total layoffs and layoff percentage
  AND total_laid_off > 0
  AND percentage_laid_off > 0;

