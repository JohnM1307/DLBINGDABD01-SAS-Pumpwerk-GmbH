/* =============================================
   SAS Projekt: Sensordatenanalyse Pumpwerk GmbH
   -- Jenner bundle: adapted from Sensordatenanalyse.sas, sections 5-7
      (boxplots, scatter, cluster analysis). Inline DATALINES sampled
      from sensordaten_produktion_pumpwerk_pumpeA/B.xlsx.
============================================= */

data sensordaten_gesamt;
    length pumpe $1;
    input Zeitstempel :datetime20. Umgebungstemperatur 'Drehzahl (RPM)'n 'Durchflussmenge (Liter/Minute)'n 'Spannung (Volt)'n 'Motortemperatur'n pumpe $;
    format Zeitstempel datetime20.;
    datalines;
01JAN2025:00:00:00 -4 980 220 396 38 A
01JAN2025:01:00:00 -5 970 210 395 37 A
01JAN2025:02:00:00 -6 965 200 394 36 A
01JAN2025:03:00:00 -5 960 190 393 36 A
01JAN2025:06:00:00 -2 1200 800 400 40 A
01JAN2025:00:00:00 -4 975 220 392 38 B
01JAN2025:01:00:00 -5 965 210 391 37 B
01JAN2025:02:00:00 -6 960 200 390 36 B
01JAN2025:20:00:00 7 1135 900 391 44 B
02JAN2025:00:00:00 5 969 340 386 35 B
;
run;

/* =============================================
   5. Visualisierung: Boxplots pro Pumpe
============================================= */
proc sgplot data=sensordaten_gesamt;
    vbox 'Drehzahl (RPM)'n / category=pumpe;
    title "Boxplots zur Ausreißererkennung pro Pumpe";
run;

/* =============================================
   6. Streudiagramm: Drehzahl vs. Durchfluss
============================================= */
proc sgplot data=sensordaten_gesamt;
    scatter x='Drehzahl (RPM)'n y='Durchflussmenge (Liter/Minute)'n / group=pumpe;
    title "Zusammenhang: Drehzahl vs. Durchflussmenge (Pumpe A & B)";
run;

/*=============================================
   7. Clusteranalyse: Gruppenbildung nach Sensorwerten
============================================= */
proc fastclus data=sensordaten_gesamt maxclusters=3 out=cluster_ergebnis;
    var
        'Drehzahl (RPM)'n
        'Durchflussmenge (Liter/Minute)'n
        'Spannung (Volt)'n
        'Motortemperatur'n;
run;

proc sgplot data=cluster_ergebnis;
    scatter x='Drehzahl (RPM)'n y='Durchflussmenge (Liter/Minute)'n / group=cluster;
    title "Clusteranalyse: Betriebszustände der Pumpen";
run;
