/* Mock monthly series standing in for Memoire1.Meteo_sync (the original reads local CSV imports) */
libname memoire1 '.';
data Memoire1.Meteo_sync;
  do var1 = 240 to 320;
    dateok = intnx("month", '01JAN1954'd, var1 - 1);
    format dateok date9.;
    TEMP   = 27 + 1.2*sin(var1*2*constant('pi')/12) + 0.3*sin(var1*1.7);
    PRCP   = 6 + 4*cos(var1*2*constant('pi')/12) + 1.5*sin(var1*0.9);
    WDSP   = 4.5 + 0.8*sin(var1*2*constant('pi')/9) + 0.4*cos(var1*2.3);
    fifty  = 15*sin(var1*2*constant('pi')/28) + 2*cos(var1*1.3);
    twenty = 10*sin(var1*2*constant('pi')/28 + 1) + 2*sin(var1*0.7);
    output;
  end;
run;

*linear model;
PROC REG DATA=Memoire1.Meteo_sync;
	MODEL TEMP = PRCP WDSP fifty twenty ;
RUN;
QUIT;
PROC REG DATA=Memoire1.Meteo_sync;
	MODEL PRCP = TEMP WDSP fifty twenty ;
RUN;
QUIT;

*heteroskedasticity and White;
PROC REG DATA=Memoire1.Meteo_sync;
	MODEL TEMP = PRCP WDSP fifty twenty  /SPEC WHITE;
RUN;
PROC REG DATA=Memoire1.Meteo_sync;
	MODEL twenty = TEMP PRCP WDSP fifty  /SPEC WHITE;
RUN;
