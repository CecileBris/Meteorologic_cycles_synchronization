libname memoire1 '.';
data Memoire1.Meteo_sync;
  do var1 = 240 to 339;
    dateok = intnx("month", '01JAN1954'd, var1 - 1);
    format dateok date9.;
    TEMP = 27 + 1.2*sin(var1*2*constant('pi')/12) + 0.02*(var1-240) + 0.3*sin(var1*1.7);
    output;
  end;
run;

/******************** Temperatures ********************/

proc ucm data=Memoire1.Meteo_sync;
id dateok interval=month; 
irregular plot=smooth; 
level plot=smooth var=0 noest ; 
slope plot=smooth var=6.94e-5; /*Hodrick-Prescott's filter : 6.94e-5 = 1/14400 (14400 reference variance associated to the slope)*/
model TEMP;
forecast outfor=Memoire1.TEMP_Cycle(rename=(S_IRREG = TEMP_smooth S_SLOPE = TEMP_Slope)); /*OUT : Irregular component i.e. residuals & Slope*/
run;
/*To select only the statistics we are interested in*/
proc sql;
   create table Memoire1.TEMP_cyc as
      select dateok, TEMP_smooth, TEMP_Slope
      from Memoire1.TEMP_Cycle;
quit;
proc print data=Memoire1.TEMP_cyc(obs=12); run;
