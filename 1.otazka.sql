/*
*  1. Rostou v průběhu let mzdy ve všech odvětvích, nebo v některých klesají?
*/

SELECT
	ft.rok, 
	ft.nazev_odvetvi,
	ft.prumerna_mzda,
	lag(ft.prumerna_mzda) OVER (PARTITION BY ft.nazev_odvetvi ORDER BY ft.rok) AS mzda_predchozi_rok,
	CASE 
		WHEN ft.prumerna_mzda > lag(ft.prumerna_mzda) OVER (PARTITION BY ft.nazev_odvetvi ORDER BY ft.rok) THEN 'Rust'
		WHEN ft.prumerna_mzda < lag(ft.prumerna_mzda) OVER (PARTITION BY ft.nazev_odvetvi ORDER BY ft.rok) THEN 'Pokles'
		WHEN lag(ft.prumerna_mzda) OVER (PARTITION BY ft.nazev_odvetvi ORDER BY ft.rok) IS NULL THEN 'Nelze urcit'
		ELSE 'Beze zmeny'
	END AS Vyvoj_mzdy
FROM t_david_musil_project_sql_primary_final ft
WHERE ft.kod_odvetvi IS NOT NULL
GROUP BY ft.rok, ft.nazev_odvetvi, ft.prumerna_mzda 
ORDER BY ft.nazev_odvetvi, ft.rok;


SELECT
    COUNT(*) FILTER (WHERE prumerna_mzda < mzda_predchozi_rok) AS pocet_poklesu,
    COUNT(DISTINCT nazev_odvetvi) FILTER (WHERE prumerna_mzda < mzda_predchozi_rok) AS pocet_odvetvi_s_poklesem
FROM (
    SELECT
		ft.rok, 
		ft.nazev_odvetvi,
		ft.prumerna_mzda,
		lag(ft.prumerna_mzda) OVER (PARTITION BY ft.nazev_odvetvi ORDER BY ft.rok) AS mzda_predchozi_rok,
		CASE 
			WHEN ft.prumerna_mzda > lag(ft.prumerna_mzda) OVER (PARTITION BY ft.nazev_odvetvi ORDER BY ft.rok) THEN 'Rust'
			WHEN ft.prumerna_mzda < lag(ft.prumerna_mzda) OVER (PARTITION BY ft.nazev_odvetvi ORDER BY ft.rok) THEN 'Pokles'
			WHEN lag(ft.prumerna_mzda) OVER (PARTITION BY ft.nazev_odvetvi ORDER BY ft.rok) IS NULL THEN 'Nelze urcit'
			ELSE 'Beze zmeny'
		END AS Vyvoj_mzdy
	FROM t_david_musil_project_sql_primary_final ft
	WHERE ft.kod_odvetvi IS NOT NULL
	GROUP BY ft.rok, ft.nazev_odvetvi, ft.prumerna_mzda 
	ORDER BY ft.nazev_odvetvi, ft.rok
) AS Vysledek;
-- V 16 odvetvich se objevil pokles, ve 3 mzda rostla stale



-- Celkovy rust nebo pokles
SELECT
	ft.nazev_odvetvi,
	MAX(CASE WHEN ft.rok = 2006 THEN ft.prumerna_mzda END) AS mzda_2006,
	MAX(CASE WHEN ft.rok = 2018 THEN ft.prumerna_mzda END) AS mzda_2018,
	CASE
		WHEN MAX(CASE WHEN ft.rok = 2018 THEN ft.prumerna_mzda END) > MAX(CASE WHEN ft.rok = 2006 THEN ft.prumerna_mzda END) THEN 'Rust'
		WHEN MAX(CASE WHEN ft.rok = 2018 THEN ft.prumerna_mzda END) < MAX(CASE WHEN ft.rok = 2006 THEN ft.prumerna_mzda END) THEN 'Pokles'
		ELSE 'Beze zmeny'
	END AS Celkovy_vyvoj
FROM t_david_musil_project_sql_primary_final ft
WHERE ft.rok IN (2006, 2018)
	AND ft.kod_odvetvi IS NOT NULL
GROUP BY ft.nazev_odvetvi
ORDER BY ft.nazev_odvetvi;
-- celkove mzda v kazdem odvetvi roste













































