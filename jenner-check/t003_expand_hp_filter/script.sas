libname memoire1 '.';
data Memoire1.Meteo_sync;
  do var1 = 240 to 339;
    dateok = intnx("month", '01JAN1954'd, var1 - 1);
    format dateok date9.;
    TEMP   = 27 + 1.2*sin(var1*2*constant('pi')/12) + 0.3*sin(var1*1.7);
    fifty  = 15*sin(var1*2*constant('pi')/28) + 2*cos(var1*1.3);
    output;
  end;
run;

/******************** Temperatures ********************/

proc expand data=Memoire1.Meteo_sync out=Memoire1.T_pbspline
method=spline plots=transformout;
	id dateok;
	convert Temp=T_trend / transformout=(hp_t 14400) ; /* Hodrick-Prescott's filter : 14400 reference variance associated to the slope */
	convert Temp=T_cycle / transformout=(hp_c 14400) ; /* Hodrick-Prescott's filter : 14400 reference variance for monthly time series */
run;
/******************** Fifty hPaN QBO ********************/
proc expand data=Memoire1.Meteo_sync out=Memoire1.F50_pbspline
method=spline plots=transformout;
	id dateok;
	convert fifty=F50_trend / transformout=(hp_t 219000) ; /* Trend result is biased here */
	convert fifty=F50_cycle / transformout=(hp_c 14400) ;
run;
proc print data=Memoire1.T_pbspline(obs=8); run;
proc print data=Memoire1.F50_pbspline(obs=8); run;
