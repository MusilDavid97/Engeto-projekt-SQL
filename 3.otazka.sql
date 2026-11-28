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
-- Nejpomaleji zdrazuji banany zlute 0,81%, ale cukr krystalovy zlevnuje s prumernym rustem -1,92%
