/* =============================================
   SAS Projekt: Kunden- & Marktanalyse Pumpwerk GmbH
   -- Jenner bundle: adapted from Verkaufsanalyse.sas, sections 8 and 12.
      proc import (xlsx) replaced with inline DATALINES sampled from
      kundenanalyse_pumpwerk_januar-april.xlsx (same columns).
============================================= */

data verkaufsanalyse;
    length Produkt $10 Region $4 Vertriebsweg $14;
    format Datum date9.;
    input Datum :date9. Produkt & $10.  Region $ Vertriebsweg $ 'Verkaufte Stückzahl'n Reklamationen Rückläufer 'Durchschnitliche Bewertung'n Folgekäufe;
    datalines;
04MAR2025 Pumpe A  Süd Direktvertrieb 190 9 2 4 2
17FEB2025 Pumpe C  Süd Fachhandel 32 0 0 4 3
21FEB2025 Pumpe C  West Fachhandel 171 5 5 4 2
10FEB2025 Pumpe A  Nord Direktvertrieb 149 7 0 5 2
25APR2025 Pumpe C  Nord Online 31 0 0 3 3
30APR2025 Pumpe A  Ost Online 176 7 1 3 1
29MAR2025 Pumpe C  Süd Fachhandel 41 0 0 3 1
15JAN2025 Pumpe B  West Direktvertrieb 88 2 1 4 2
;
run;

/* =============================================
   8. Korrelation Bewertung ↔ Folgekäufe
============================================= */
proc corr data=verkaufsanalyse;
    var 'Durchschnitliche Bewertung'n Folgekäufe;
    title "Korrelation: Bewertung und Folgekäufe";
run;

/* =============================================
   12. Folgekäufe je Produkt (TOP 5)
============================================= */
proc sql;
    create table folge_top5 as
    select Produkt, sum(Folgekäufe) as Gesamt_Folgekauf
    from verkaufsanalyse
    group by Produkt
    order by Gesamt_Folgekauf desc;
quit;

proc print data=folge_top5(obs=5);
    title "Top 5 Produkte mit den meisten Folgekäufen";
run;
