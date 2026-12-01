# Engeto projekt SQL
Zdravím, mé jméno je David Musil a tohle je můj SQL projekt pro získání certifikátu pro akademii Engeto. Cílem projektu je porovnat vývoj průměrných mezd a cen vybraných potravin v České republice a odpovědět na pět výzkumných otázek. Doplňkově jsou připravena data o HDP, GINI koeficientu a populaci evropských států.

## Postup tvorby tabulek
- Nejprve jsem zjistil dostupné období zdrojových dat. Mzdová data obsahují roky 2000–2021 a ceny potravin roky 2006–2018. Pro analýzu jsem proto použil společné období 2006–2018
- Dále jsem zjistil jaký value_type_code je pro průměrnou hrubou mzdu (5958) a jaký calculation_code je pro přepočtený počet na plné úvazky (200)
- Potom jsem vytvořil dva pomocné pohledy: - dm_prumerna_mzda - průměrné roční mzdy podle jednotlivých odvětví záznamů s value_type_code 5958 a calculation_code 200<br>
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;- dm_prumerna_cena - průměrné roční ceny jednotlivých potravin za ČR
- Tyto pohledy jsem propojil podle roku a vytvořil primární tabulku t_david_musil_project_sql_primary_final
- Dále jsem propojil tabulky countries a economies a vytvořil sekundární tabulku t_david_musil_project_sql_secondary_final, která obsahuje HDP, GINI koeficient a populaci evropských států mezi roky 2006 a 2018
- Chybějící hodnoty jsem ponechal jako NULL, aby nedošlo ke zkreslení výsledků

## Výzkumné otázky:
<ins>1. Rostou v průběhu let mzdy ve všech odvětvích, nebo v některých klesají?</ins>
   - Odfiltroval jsem pryč celorepublikový průměr
   - Pomocí LAG jsem si přidal mzdu předchozí rok a v CASE jsem si určil kde byl Růst, Pokles a které nelze určit
   - Vzal jsem si celý kód, hodil jako vnořený select a v COUNT jsem si vyfiltroval a spočítal kolikrát byl pokles a v druhém COUNT jsem spočítal v kolika odvětvích byl pokles
   - Ještě navíc jsem si zjistil celkový vývoj, porovnal jsem mzdy v každém odvětví v letech 2006 a 2018 a zjistil, jestli je tam růst nebo pokles
   
   **Odpověď:** Mzdy nerostly nepřetržitě. V období 2006–2018 došlo k 25 meziročním poklesům v 16 z 19 odvětví. Celkově ale mzdy rostou.

<ins>2. Kolik je možné si koupit litrů mléka a kilogramů chleba za první a poslední srovnatelné období v dostupných datech cen a mezd?</ins>
   - Vyfiltroval jsem si roky 2006 a 2018 a potraviny Chléb konzumní kmínový a Mléko polotučné pasterované
   - Odfiltroval jsem pryč všechna odvětví a nechal pouze celorepublikový průměr
   - Průměrnou mzdu jsem vydělil cenou a vynásobil množstvím 
   
   **Odpověď:** - V prvním srovnatelném období v dostupných datech cen a mezd (2006) bylo možné si koupit 1 212 kg chleba a 1 353 litrů mléka.<br>
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;- V posledním srovnatelném období v dostupných datech cen a mezd (2018) bylo možné si koupit 1 1322 kg chleba a 1 617 litrů mléka.

<ins>3. Která kategorie potravin zdražuje nejpomaleji (je u ní nejnižší percentuální meziroční nárůst)?</ins>
   - Pomocí LAG jsem si vytvořil sloupeček s cenami předchozí rok
   - Vypočítal jsem si procentuální rozdíl o kolik cena stoupla/klesla
   - Zaokrouhlil jsem na 2 desetinné místa a srovnal vzestupně
   
   **Odpověď:** Cukr krystalový zlevňuje, jeho průměrný růst je -1,92%. Nejpomaleji však zdražují Banány žluté (0,81%). 

<ins>4. Existuje rok, ve kterém byl meziroční nárůst cen potravin výrazně vyšší než růst mezd (větší než 10 %)?</ins>
   - Vytvořil jsem si sloupeček s cenami přechozí rok pomocí LAG
   - Dalším nádherným vzorečkem jsem si spočítal procentuální nárůst
   - Odfiltroval jsem pryč všechna odvětví a nechal pouze celorepublikový průměr za každý rok
   - Udělal jsem si další sloupeček se mzdami předchozí rok a vypočítal procentuální nárůst
   - Meziroční růsty jsem od sebe odečetl a zjistil rozdíl
   - Pomocí CASE jsem si nechal vypsat, jestli byl rozdíl větší jak 10 (Ano/Ne)
   
   **Odpověď:** Neexistuje. Největší rozdíl nastal v roce 2013 a činil 6,14 p.b.

<ins>5. Má výška HDP vliv na změny ve mzdách a cenách potravin? Neboli, pokud HDP vzroste výrazněji v jednom roce, projeví se to na cenách potravin či mzdách ve stejném nebo následujícím roce výraznějším růstem?</ins>
   - Zjistil jsem si, že nejlepší způsob bude korelace
   - Zkopíroval jsem SQL na předchozí otázce, protože jsem potřeboval vědět meziroční růst cen a mezd
   - Ze sekundární tabulky jsem si vytáhl HDP
   - Pomocí LAG jsem zjistil HDP předchozí rok a vypočítal meziroční růst HDP
   - Použil jsem LEAD na zjištění meziročního růstu cen a mezd následující rok
   - Vyfiltroval jsem si pouze Česko
   - Pomocí korelace jsem porovnával meziroční růst cen a mezd a meziroční růst cen a mezd následující rok s meziročním růstem HDP
   
   **Odpověď:** Výsledek ukázal že souvislost HDP x mzdy ve stejném roce je středně pozitivní (0,486), HDP x ceny ve stejném roce je též středně pozitivní (0,425), HDP x mzdy v následujícím roce je silnější pozitivní (0,70) a HDP x ceny v dalším roce je téměř žádná (0,053). Když roste HDP, většinou rostou i mzdy, hlavně v následujícím roce. U cen potravin to ale tak jasné není. Nedá se s jistotou říct, že za růst mezd a cen může právě HDP, protože máme data jen za poměrně krátké období 2006–2018.


## Chybějící hodnoty: 
- V tabulce mezd některé záznamy nemají přiřazené odvětví, ale hodnotu mzdy obsahují, bral jsem je tedy jako celorepublikový průměr
- U cen potravin nejsou všechny kategorie dostupné za celé období
- V sekundární tabulce chybí 37 hodnot HDP a 124 hodnot GINI koeficientu
