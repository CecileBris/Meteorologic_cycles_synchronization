libname memoire1 '.';
data Memoire1.Meteo_pm;
  do var1 = 1 to 90;
    dateok = intnx("month", '01JAN1954'd, var1 - 1);
    format dateok date9.;
    r_f50  = sin(var1*2*constant('pi')/28) + 0.2*cos(var1*1.3);
    r_temp = 0.6*sin((var1-3)*2*constant('pi')/28) + 0.3*sin(var1*1.1);
    r_prcp = 0.5*cos(var1*2*constant('pi')/12) + 0.2*sin(var1*0.8);
    output;
  end;
run;

proc timeseries data=Memoire1.Meteo_pm out=Memoire1.CCMeteo_pm;
var r_f50 r_temp r_prcp ; 
run;

/* TEMP FIFTY comparison */

proc timeseries data=Memoire1.CCMeteo_pm OUTCROSSCORR=Memoire1.CCTF(rename=(CCF=CCTF)); /* Calculates the cross-correlation & OUT in CC */
var r_temp; 
crossvar  r_f50; 
crosscorr lag n ccf ccfprob; /*crosscorrelation, lag, nomber of used data, ccf : crossed-correlation, ccfprob : probability of ccf -> pvalue .*/
run; 
/* PRCP TEMP comparison */

proc timeseries data=Memoire1.CCMeteo_pm OUTCROSSCORR=Memoire1.CCPT(rename=(CCF=CCPT)); 
var r_prcp; 
crossvar  r_temp; 
crosscorr lag n ccf ccfprob; 
run; 
proc print data=Memoire1.CCTF(obs=10); run;
