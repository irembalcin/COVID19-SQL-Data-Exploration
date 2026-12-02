# COVID19-SQL-Data-Exploration
# COVID-19 Global Data Exploration with SQL

## Project Overview
This project explores global COVID-19 infection, mortality, and vaccination trends using T-SQL in Microsoft SQL Server Management Studio (SSMS). The analysis transforms raw epidemiological records into structured insights across countries, continents, and timeline phases.

## Dataset
* **Source:** Our World in Data (COVID-19 Dataset)
* **Tables:** `CovidDeaths` and `CovidVaccinations` (~85,000 records each)

## SQL Techniques Demonstrated
* **Data Cleaning & Type Casting:** Handling `NULL` continent summaries and converting string fields using `CAST`, `CONVERT`, and `NULLIF` to prevent division-by-zero errors.
* **Aggregations & Time-Series Grouping:** Calculating country-level infection rates, continental death counts, and monthly pandemic waves via `GROUP BY`, `MAX`, `SUM`, `YEAR`, and `MONTH`.
* **Conditional Segmentation:** Comparing pre-vaccination (2020) and vaccination rollout (2021+) mortality rates using `CASE WHEN`.
* **Joins & Window Functions:** Merging mortality and vaccination tables with `JOIN` and computing cumulative vaccination counts per country via `SUM() OVER (PARTITION BY ... ORDER BY ...)`.
* **Reusable SQL Objects:** Structuring multi-step calculations with **CTEs**, **Temp Tables**, and persistent **Views** (`PercentPopulationVaccinated`) ready for BI visualization tools.
