USE PortfolioProject;

SELECT location, date, total_cases, new_cases, total_deaths, population
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL
ORDER BY location, date;

SELECT location, date, total_cases, total_deaths,
       (CAST(total_deaths AS float) / NULLIF(CAST(total_cases AS float), 0)) * 100 AS DeathPercentage
FROM dbo.CovidDeaths
WHERE location LIKE '%Turkey%'
  AND continent IS NOT NULL
ORDER BY location, date;

SELECT location, population,
       MAX(CAST(total_cases AS float)) AS HighestInfectionCount,
       MAX((CAST(total_cases AS float) / population)) * 100 AS PercentPopulationInfected
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY location, population
ORDER BY PercentPopulationInfected DESC;

SELECT location,
       MAX(CAST(total_deaths AS int)) AS TotalDeathCount
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY TotalDeathCount DESC;

SELECT continent,
       MAX(CAST(total_deaths AS int)) AS TotalDeathCount
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY TotalDeathCount DESC;

SELECT SUM(CAST(new_cases AS float)) AS TotalCases,
       SUM(CAST(new_deaths AS int)) AS TotalDeaths,
       (SUM(CAST(new_deaths AS float)) / NULLIF(SUM(CAST(new_cases AS float)), 0)) * 100 AS DeathPercentage
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL;

SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
       SUM(CONVERT(bigint, vac.new_vaccinations)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM dbo.CovidDeaths dea
JOIN dbo.CovidVaccinations vac
    ON dea.location = vac.location
   AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
ORDER BY dea.location, dea.date;


WITH PopvsVac (Continent, Location, Date, Population, New_Vaccinations, RollingPeopleVaccinated)
AS
(
    SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
           SUM(CONVERT(bigint, vac.new_vaccinations)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
    FROM dbo.CovidDeaths dea
    JOIN dbo.CovidVaccinations vac
        ON dea.location = vac.location
       AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL
)
SELECT *, (CAST(RollingPeopleVaccinated AS float) / Population) * 100 AS PercentPopulationVaccinated
FROM PopvsVac
ORDER BY Location, Date;


DROP TABLE IF EXISTS #PercentPopulationVaccinated;

CREATE TABLE #PercentPopulationVaccinated
(
    Continent nvarchar(255),
    Location nvarchar(255),
    Date datetime,
    Population numeric,
    New_vaccinations numeric,
    RollingPeopleVaccinated numeric
);

INSERT INTO #PercentPopulationVaccinated
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
       SUM(CONVERT(bigint, vac.new_vaccinations)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM dbo.CovidDeaths dea
JOIN dbo.CovidVaccinations vac
    ON dea.location = vac.location
   AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;

SELECT *, (RollingPeopleVaccinated / Population) * 100 AS PercentPopulationVaccinated
FROM #PercentPopulationVaccinated
ORDER BY Location, Date;

SELECT YEAR(date) AS Year,
       MONTH(date) AS Month,
       SUM(CAST(new_cases AS float)) AS MonthlyCases,
       SUM(CAST(new_deaths AS int)) AS MonthlyDeaths,
       (SUM(CAST(new_deaths AS float)) / NULLIF(SUM(CAST(new_cases AS float)), 0)) * 100 AS MonthlyDeathPercentage
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY YEAR(date), MONTH(date)
ORDER BY Year, Month;

SELECT CASE 
           WHEN YEAR(date) = 2020 THEN 'Pre-Vaccination (2020)'
           ELSE 'Vaccination Rollout (2021+)'
       END AS Period,
       SUM(CAST(new_cases AS float)) AS TotalCases,
       SUM(CAST(new_deaths AS int)) AS TotalDeaths,
       (SUM(CAST(new_deaths AS float)) / NULLIF(SUM(CAST(new_cases AS float)), 0)) * 100 AS DeathPercentage
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY CASE 
             WHEN YEAR(date) = 2020 THEN 'Pre-Vaccination (2020)'
             ELSE 'Vaccination Rollout (2021+)'
         END;

GO
CREATE VIEW PercentPopulationVaccinated AS
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
       SUM(CONVERT(bigint, vac.new_vaccinations)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM dbo.CovidDeaths dea
JOIN dbo.CovidVaccinations vac
    ON dea.location = vac.location
   AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;
GO
