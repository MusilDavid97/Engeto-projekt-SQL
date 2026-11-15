/*
* 5. Má výška HDP vliv na změny ve mzdách a cenách potravin? Neboli, pokud HDP vzroste výrazněji v jednom roce, 
*    projeví se to na cenách potravin či mzdách ve stejném nebo následujícím roce výraznějším růstem?
*/


SELECT
	corr(souvislost.mezirocni_rust_hdp, souvislost.mezirocni_rust_mezd) AS souvislost_rustu_HDP_a_rustu_mzdy,
	corr(souvislost.mezirocni_rust_hdp, souvislost.mezirocni_rust_ceny) AS souvislost_rustu_HDP_a_rustu_ceny,
	corr(souvislost.mezirocni_rust_hdp, souvislost.mezirocni_rust_mezd_nasledujici_rok) AS souvislost_rustu_HDP_a_rustu_mzdy_nasledujici_rok,
	corr(souvislost.mezirocni_rust_hdp, souvislost.mezirocni_rust_ceny_nasledujici_rok) AS souvislost_rustu_HDP_a_rustu_ceny_nasledujici_rok
FROM (
	SELECT
		vysledek.rok,
		vysledek.mezirocni_rust_hdp,
		vysledek.mezirocni_rust_mezd,
		vysledek.mezirocni_rust_ceny,
		lead(vysledek.mezirocni_rust_mezd) OVER (ORDER BY vysledek.rok) AS mezirocni_rust_mezd_nasledujici_rok,
		lead(vysledek.mezirocni_rust_ceny) OVER (ORDER BY vysledek.rok) AS mezirocni_rust_ceny_nasledujici_rok
	FROM (
		SELECT 
			st.rok,
			st.gdp AS HDP,
			lag(st.gdp) OVER (PARTITION BY st.nazev_zeme ORDER BY st.rok) AS HDP_predchozi_rok,
			round(((st.gdp - lag(st.gdp) OVER (PARTITION BY st.nazev_zeme ORDER BY st.rok)) / nullif(lag(st.gdp) OVER (PARTITION BY st.nazev_zeme ORDER BY st.rok), 0)* 100)::NUMERIC, 2) AS mezirocni_rust_HDP,
			mzdy_a_ceny.mezirocni_rust_mezd,
			mzdy_a_ceny.mezirocni_rust_ceny 
		FROM t_david_musil_project_sql_secondary_final st
		JOIN (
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
		) AS mzdy_a_ceny ON st.rok = mzdy_a_ceny.rok
		WHERE st.nazev_zeme = 'Czech Republic'
	) AS vysledek
) AS souvislost;

-- vliv HDP na mzdy je mozny, ale nasimi daty neni prokazany, vliv na ceny potravin take nelze jednoznacne potvrdit, nejsilnejsi byl zjisten u rustu mezd nasledujici rok 


























