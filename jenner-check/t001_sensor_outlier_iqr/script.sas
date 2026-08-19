/* =============================================
   SAS Projekt: Sensordatenanalyse Pumpwerk GmbH
   Ziel: Sensordaten von 2 Pumpen vergleichen
   -- Jenner bundle: adapted from Sensordatenanalyse.sas, steps 1-4.
      proc import (xlsx) replaced with inline DATALINES sampled from
      the repo's sensordaten_produktion_pumpwerk_pumpeA/B.xlsx (same
      columns/units), since run_jenner.sh uploads script text only.
============================================= */

/* Pumpe A - sample rows drawn from sensordaten_produktion_pumpwerk_pumpeA.xlsx */
data pumpe_a;
    length pumpe $1;
    input Zeitstempel :datetime20. Umgebungstemperatur 'Drehzahl (RPM)'n 'Durchflussmenge (Liter/Minute)'n 'Spannung (Volt)'n 'Motortemperatur'n;
    pumpe = "A";
    format Zeitstempel datetime20.;
    datalines;
01JAN2025:00:00:00 -4 980 220 396 38
01JAN2025:01:00:00 -5 970 210 395 37
01JAN2025:02:00:00 -6 965 200 394 36
01JAN2025:03:00:00 -5 960 190 393 36
01JAN2025:04:00:00 -4 955 180 392 35
01JAN2025:05:00:00 -3 960 200 395 36
01JAN2025:06:00:00 -2 1200 800 400 40
01JAN2025:07:00:00 -1 975 215 397 37
01JAN2025:08:00:00 0 965 205 396 37
01JAN2025:09:00:00 1 958 195 394 36
;
run;

/* Pumpe B - sample rows drawn from sensordaten_produktion_pumpwerk_pumpeB.xlsx */
data pumpe_b;
    length pumpe $1;
    input Zeitstempel :datetime20. Umgebungstemperatur 'Drehzahl (RPM)'n 'Durchflussmenge (Liter/Minute)'n 'Spannung (Volt)'n 'Motortemperatur'n;
    pumpe = "B";
    format Zeitstempel datetime20.;
    datalines;
01JAN2025:00:00:00 -4 975 220 392 38
01JAN2025:01:00:00 -5 965 210 391 37
01JAN2025:02:00:00 -6 960 200 390 36
01JAN2025:03:00:00 -5 958 195 390 36
01JAN2025:20:00:00 7 1135 900 391 44
01JAN2025:21:00:00 8 1042 670 390 41
01JAN2025:22:00:00 7 989 490 388 38
01JAN2025:23:00:00 6 978 380 387 36
02JAN2025:00:00:00 5 969 340 386 35
02JAN2025:01:00:00 6 972 330 386 35
;
run;

/* Schritt 3: Zusammenführung der beiden Pumpendatensätze in eine gemeinsame Tabelle */
data sensordaten_gesamt;
    set pumpe_a pumpe_b; /* Kombiniert die Daten von Pumpe A und B */
run;

/* =============================================
   2. Ermittlung von IQR-basierten Grenzwerten
   → Grundlage für Ausreißererkennung
   (angepasst auf 1.0 * IQR für empfindlichere Erkennung)
============================================= */
proc univariate data=sensordaten_gesamt noprint;
    var
        'Drehzahl (RPM)'n
        'Durchflussmenge (Liter/Minute)'n
        'Spannung (Volt)'n
        'Motortemperatur'n;
    output out=grenzen
        q1=dreh_q1 durchfluss_q1 spannung_q1 temp_q1
        q3=dreh_q3 durchfluss_q3 spannung_q3 temp_q3;
run;

/* =============================================
   3. Berechnung der IQR-Grenzen (1.0 * IQR)
      → Für spätere Ausreißererkennung
=============================================*/
data grenzen_berechnet;
    set grenzen;
    dreh_iqr = dreh_q3 - dreh_q1;
    dreh_unter = dreh_q1 - 1.0 * dreh_iqr;
    dreh_ober = dreh_q3 + 1.0 * dreh_iqr;

    durchfluss_iqr = durchfluss_q3 - durchfluss_q1;
    durchfluss_unter = durchfluss_q1 - 1.0 * durchfluss_iqr;
    durchfluss_ober = durchfluss_q3 + 1.0 * durchfluss_iqr;

    spannung_iqr = spannung_q3 - spannung_q1;
    spannung_unter = spannung_q1 - 1.0 * spannung_iqr;
    spannung_ober = spannung_q3 + 1.0 * spannung_iqr;

    temp_iqr = temp_q3 - temp_q1;
    temp_unter = temp_q1 - 1.0 * temp_iqr;
    temp_ober = temp_q3 + 1.0 * temp_iqr;
run;

/*=============================================
   4. Vergleich der Originaldaten mit den IQR-Grenzen + Empfehlungen
      → Ausreißer markieren, Empfehlung ergänzen
============================================= */
data ausreisser;
    if _n_ = 1 then set grenzen_berechnet;
    set sensordaten_gesamt;
    length Anomalie Empfehlung $200;

    if 'Drehzahl (RPM)'n < dreh_unter or 'Drehzahl (RPM)'n > dreh_ober then do;
        Anomalie = catx(', ', Anomalie, 'Drehzahl');
        Empfehlung = catx(' ', Empfehlung, 'Motorkontrolle empfohlen.');
    end;

    if 'Durchflussmenge (Liter/Minute)'n < durchfluss_unter or 'Durchflussmenge (Liter/Minute)'n > durchfluss_ober then do;
        Anomalie = catx(', ', Anomalie, 'Durchfluss');
        Empfehlung = catx(' ', Empfehlung, 'Pumpenleistung überprüfen.');
    end;

    if 'Spannung (Volt)'n < spannung_unter or 'Spannung (Volt)'n > spannung_ober then do;
        Anomalie = catx(', ', Anomalie, 'Spannung');
        Empfehlung = catx(' ', Empfehlung, 'Elektrik/Frequenzumrichter prüfen.');
    end;

    if 'Motortemperatur'n < temp_unter or 'Motortemperatur'n > temp_ober then do;
        Anomalie = catx(', ', Anomalie, 'Temperatur');
        Empfehlung = catx(' ', Empfehlung, 'Wärmeentwicklung zu hoch, Kühlsystem überprüfen.');
    end;

    if Anomalie ne '' then output;
run;

proc print data=ausreisser;
    title "Identifizierte Ausreißer mit Empfehlungen für Wartung";
run;
