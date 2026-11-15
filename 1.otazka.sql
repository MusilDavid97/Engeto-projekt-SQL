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
GROUP BY ft.nazev_odvetvi
ORDER BY ft.nazev_odvetvi;
-- celkove mzda v kazdem odvetvi roste

----------------------------------------------------------------------------------------------------------------------------------------------------
/*
* 2. Kolik je možné si koupit litrů mléka a kilogramů chleba za první a poslední srovnatelné období v dostupných datech cen a mezd?
*/

SELECT
	ft.rok,
	round(avg(ft.prumerna_mzda)::NUMERIC, 2) AS prumerna_mzda,
	ft.nazev_potraviny,
	ft.prumerna_cena,
	ft.mnozstvi,
	ft.jednotka,
	round((avg(ft.prumerna_mzda) / nullif(ft.prumerna_cena, 0) * ft.mnozstvi)::NUMERIC, 2) AS kolik_lze_koupit
FROM t_david_musil_project_sql_primary_final ft
WHERE ft.rok in (2006, 2018) AND ft.nazev_potraviny IN ('Chléb konzumní kmínový', 'Mléko polotučné pasterované')
GROUP BY ft.rok, ft.nazev_potraviny, ft.prumerna_cena, ft.mnozstvi, ft.jednotka 
ORDER BY ft.rok, ft.nazev_potraviny; 
-- V roce 2006 lze koupit 1312,98kg chleba a 1465.73l mleka
-- V roce 2018 lze koupit 1365.16kg chleba a 1669.60l mleka

----------------------------------------------------------------------------------------------------------------------------------------------------
/*
* 3. Která kategorie potravin zdražuje nejpomaleji (je u ní nejnižší percentuální meziroční nárůst)?
*/

SELECT
	vysledek.nazev_potraviny, 
	round(avg(vysledek.mezirocni_zmena), 2) AS prumerny_rust
FROM (
	SELECT
		ft.rok,
		ft.nazev_potraviny,
		ft.prumerna_cena,
		lag(ft.prumerna_cena) OVER (PARTITION BY ft.nazev_potraviny ORDER BY ft.rok) AS cena_predchozi_rok,
		round(((ft.prumerna_cena - lag(ft.prumerna_cena) OVER (PARTITION BY ft.nazev_potraviny ORDER BY ft.rok)) / nullif(lag(ft.prumerna_cena) OVER (PARTITION BY ft.nazev_potraviny ORDER BY ft.rok), 0) * 100)::NUMERIC, 2) AS mezirocni_zmena 
	FROM t_david_musil_project_sql_primary_final ft
	GROUP BY ft.rok, ft.nazev_potraviny, ft.prumerna_cena
) AS vysledek
GROUP BY vysledek.nazev_potraviny
ORDER BY prumerny_rust ASC; 
-- Nejpomaleji zdrazuje Cukr krystalový, cena klesa a prumerny narust je -1.92%

----------------------------------------------------------------------------------------------------------------------------------------------------
/*
* 4. Existuje rok, ve kterém byl meziroční nárůst cen potravin výrazně vyšší než růst mezd (větší než 10 %)?
*/

SELECT
	mzda_vysledek.rok,
	round((mzda_vysledek.prumerna_rocni_mzda - mzda_vysledek.mzda_predchozi_rok) / nullif(mzda_vysledek.mzda_predchozi_rok, 0) * 100, 2) AS mezirocni_rust_mezd,
	ceny.mezirocni_rust_ceny,
	ceny.mezirocni_rust_ceny - round((mzda_vysledek.prumerna_rocni_mzda - mzda_vysledek.mzda_predchozi_rok) / nullif(mzda_vysledek.mzda_predchozi_rok, 0) * 100, 2) AS rozdil,
	CASE 
		WHEN ceny.mezirocni_rust_ceny - round((mzda_vysledek.prumerna_rocni_mzda - mzda_vysledek.mzda_predchozi_rok) / nullif(mzda_vysledek.mzda_predchozi_rok, 0) * 100, 2) > 10 THEN 'Ano'
		ELSE 'Ne'
	END AS rozdil_vetsi_jak_10_procent
FROM (
	SELECT
		ft.rok,
		round(avg(ft.prumerna_mzda)::NUMERIC, 2) AS prumerna_rocni_mzda,
		lag(round(avg(ft.prumerna_mzda)::NUMERIC, 2)) OVER (ORDER BY ft.rok) AS mzda_predchozi_rok
	FROM t_david_musil_project_sql_primary_final ft
	GROUP BY ft.rok
) AS mzda_vysledek
JOIN (
	SELECT
		cena_vysledek.rok,
		round(avg(cena_vysledek.mezirocni_rust_ceny), 2) AS mezirocni_rust_ceny
	FROM (
		SELECT
			ft.rok,
			ft.nazev_potraviny,
			ft.prumerna_cena,
			lag(ft.prumerna_cena) OVER (PARTITION BY ft.nazev_potraviny ORDER BY ft.rok) AS cena_predchozi_rok,
			round(((ft.prumerna_cena - lag(ft.prumerna_cena) OVER (PARTITION BY ft.nazev_potraviny ORDER BY ft.rok)) / nullif(lag(ft.prumerna_cena) OVER (PARTITION BY ft.nazev_potraviny ORDER BY ft.rok), 0) * 100)::NUMERIC, 2) AS mezirocni_rust_ceny 
		FROM t_david_musil_project_sql_primary_final ft
		GROUP BY ft.rok, ft.nazev_potraviny, ft.prumerna_cena
	) AS cena_vysledek
	GROUP BY cena_vysledek.rok
) AS ceny ON mzda_vysledek.rok = ceny.rok 
WHERE mzda_vysledek.mzda_predchozi_rok IS NOT NULL
ORDER BY mzda_vysledek.rok;
-- Nikde nebyl rust cen vetsi nez rust mezd o 10 a vice procent












































