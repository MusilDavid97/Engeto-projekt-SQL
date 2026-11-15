/*
 * První tabulka
 */

SELECT 
	MIN(cp.payroll_year) AS prvni_rok,
	MAX(cp.payroll_year) AS posledni_rok
FROM czechia_payroll cp; 
-- roky 2000 az 2021

SELECT
	date_part('year', MIN(cp.date_from)) AS prvni_rok,
	date_part('year', MAX(cp.date_from)) AS posledni_rok
FROM czechia_price cp; 
-- roky 2006 az 2018
-- Spolecne roky 2006 - 2018

SELECT *
FROM czechia_payroll cp;
-- value type code 5958 - prumerna hruba mzda
-- calculation code 200 - tis.osob

CREATE OR REPLACE VIEW dm_prumerna_mzda AS
SELECT
	cp.payroll_year AS rok,
	cpib.code,
	cpib.name,
	avg(cp.value) AS prumerna_mzda
FROM czechia_payroll cp
JOIN czechia_payroll_calculation cpc ON cp.calculation_code = cpc.code
JOIN czechia_payroll_industry_branch cpib ON cp.industry_branch_code = cpib.code
JOIN czechia_payroll_unit cpu ON cp.unit_code = cpu.code
JOIN czechia_payroll_value_type cpvt ON cp.value_type_code = cpvt.code 
WHERE cp.value IS NOT NULL
	AND cp.value_type_code = 5958
	AND cp.calculation_code = 200
	AND cp.payroll_year BETWEEN 2006 AND 2018
GROUP BY cp.payroll_year, cpib.code, cpib.name 
ORDER BY cp.payroll_year;
-- tabulka se mzdama dm_prumerna_mzda

CREATE OR REPLACE VIEW dm_prumerna_cena AS
SELECT
	date_part('year', cp.date_from) AS rok,
	cpc.code,
	cpc.name,
	cpc.price_value, 
	cpc.price_unit,
	round(avg(cp.value)::numeric, 2) AS prumerna_cena
FROM czechia_price cp 
JOIN czechia_price_category cpc ON cp.category_code = cpc.code 
WHERE cp.value IS NOT NULL
	AND cp.region_code IS NULL
GROUP BY rok, cpc.code, cpc.name, cpc.price_value, cpc.price_unit
ORDER BY rok;
-- tabulka s cenama dm_prumerna_cena

CREATE TABLE t_david_musil_project_sql_primary_final AS
SELECT
	dpm.rok,
	dpm.code AS kod_odvetvi,
	dpm.name AS nazev_odvetvi,
	dpm.prumerna_mzda,
	dpc.code AS kod_potraviny,
	dpc.name AS nazev_potraviny,
	dpc.price_value AS mnozstvi,
	dpc.price_unit AS jednotka,
	dpc.prumerna_cena 
FROM dm_prumerna_mzda dpm 
JOIN dm_prumerna_cena dpc ON dpm.rok = dpc.rok
ORDER BY rok, nazev_odvetvi, nazev_potraviny; 
-- finalni prvni tabulka

SELECT *
FROM t_david_musil_project_sql_primary_final tdmpspf; 



-----------------------------------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------------------------------

/*
 * Druhá tabulka
 */

CREATE TABLE t_david_musil_project_sql_secondary_final AS
SELECT
	c.country AS nazev_zeme,
	e.year AS rok,
	e.gdp,
	e.gini, 
	e.population AS populace
FROM countries c
JOIN economies e ON c.country = e.country
WHERE c.continent = 'Europe'
	AND e.year BETWEEN 2006 AND 2018
ORDER BY nazev_zeme, rok; 
-- druha finalni tabulka

SELECT *
FROM t_david_musil_project_sql_secondary_final tdmpssf; 









