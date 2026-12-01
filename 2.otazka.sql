/*
* 2. Kolik je možné si koupit litrů mléka a kilogramů chleba za první a poslední srovnatelné období v dostupných datech cen a mezd?
*/

SELECT
	ft.rok,
	ft.prumerna_mzda,
	ft.nazev_potraviny,
	ft.prumerna_cena,
	ft.mnozstvi,
	ft.jednotka,
	round((ft.prumerna_mzda / nullif(ft.prumerna_cena, 0) * ft.mnozstvi)::NUMERIC, 0) AS kolik_lze_koupit
FROM t_david_musil_project_sql_primary_final ft
WHERE ft.rok in (2006, 2018) 
	AND ft.nazev_potraviny IN ('Chléb konzumní kmínový', 'Mléko polotučné pasterované')
	AND ft.kod_odvetvi IS NULL
ORDER BY ft.rok, ft.nazev_potraviny; 
-- V roce 2006 lze koupit 1212 kg chleba a 1353 l mleka
-- V roce 2018 lze koupit 1322 kg chleba a 1617 l mleka