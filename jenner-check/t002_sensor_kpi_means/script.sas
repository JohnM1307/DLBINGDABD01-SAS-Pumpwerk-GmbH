/* =============================================
   SAS Projekt: Sensordatenanalyse Pumpwerk GmbH
   -- Jenner bundle: adapted from Sensordatenanalyse.sas, section 12
      (KPI-Dashboard). Data reduced to inline DATALINES sampled from
      sensordaten_produktion_pumpwerk_pumpeA/B.xlsx.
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
01JAN2025:04:00:00 -4 955 180 392 35 A
01JAN2025:00:00:00 -4 975 220 392 38 B
01JAN2025:01:00:00 -5 965 210 391 37 B
01JAN2025:02:00:00 -6 960 200 390 36 B
01JAN2025:03:00:00 -5 958 195 390 36 B
02JAN2025:00:00:00 5 969 340 386 35 B
;
run;

/* =============================================
   12. KPI-Dashboard
   → Durchschnittswerte, Auslastung
============================================= */

/* 12a. Durchschnittswerte pro Pumpe */
proc means data=sensordaten_gesamt mean maxdec=1;
    class pumpe;
    var 'Drehzahl (RPM)'n 'Spannung (Volt)'n 'Durchflussmenge (Liter/Minute)'n 'Motortemperatur'n;
    title "Durchschnittswerte je Pumpe";
run;

/* 12b. Auslastung = Summe Durchflussmenge je Pumpe */
proc means data=sensordaten_gesamt sum maxdec=0;
    class pumpe;
    var 'Durchflussmenge (Liter/Minute)'n;
    title "Pumpenauslastung (Summe Durchfluss)";
run;
