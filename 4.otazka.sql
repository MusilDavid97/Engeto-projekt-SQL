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
		round(ft.prumerna_mzda::NUMERIC, 2) AS prumerna_rocni_mzda,
		lag(round(ft.prumerna_mzda::NUMERIC, 2)) OVER (ORDER BY ft.rok) AS mzda_predchozi_rok
	FROM t_david_musil_project_sql_primary_final ft
	WHERE ft.kod_odvetvi IS NULL
	GROUP BY ft.rok, ft.prumerna_mzda 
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
-- Nikde nebyl rust cen vetsi nez rust mezd o 10 a vice procentnich bodu












