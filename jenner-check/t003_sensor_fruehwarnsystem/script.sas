/* =============================================
   SAS Projekt: Sensordatenanalyse Pumpwerk GmbH
   -- Jenner bundle: adapted from Sensordatenanalyse.sas, section 11
      ("Frühwarnsystem"): flags a warning when 3+ anomalies occur for
      the same pump within a 2-hour window. Feeds the DATA step
      directly with pre-flagged "ausreisser" rows (a minimal stand-in
      for the IQR-flagged output of steps 1-4) so the RETAIN/first.pumpe
      early-warning logic itself is exercised end to end.
============================================= */

data ausreisser;
    length pumpe $1;
    input pumpe $ Zeitstempel :datetime20.;
    format Zeitstempel datetime20.;
    datalines;
A 01JAN2025:06:00:00
A 01JAN2025:07:00:00
A 01JAN2025:08:00:00
A 01JAN2025:14:00:00
B 01JAN2025:20:00:00
B 01JAN2025:21:00:00
B 01JAN2025:23:00:00
;
run;

/* Basis: vorhandene Ausreißerdaten aus vorherigem Schritt */
proc sort data=ausreisser;
    by pumpe Zeitstempel;
run;

data fruehwarnung;
    set ausreisser;
    by pumpe;
    retain count_wert letzte_zeitpunkt;

    if first.pumpe then do;
        count_wert = 0;
        letzte_zeitpunkt = .;
    end;

    delta_stunden = intck('hour', letzte_zeitpunkt, Zeitstempel);

    if . < delta_stunden <= 2 then count_wert + 1;
    else count_wert = 1;

    if count_wert >= 3 then Warnung = "FRÜHWARNUNG: Mehrere Anomalien in kurzer Zeit";

    letzte_zeitpunkt = Zeitstempel;
run;

proc print data=fruehwarnung;
    where Warnung ne '';
    title "Frühwarnsystem: Kritische Zeitfenster";
run;
