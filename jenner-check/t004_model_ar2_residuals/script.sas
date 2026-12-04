libname memoire1 '.';
data Memoire1.Meteo_sync;
  do var1 = 240 to 339;
    dateok = intnx("month", '01JAN1954'd, var1 - 1);
    format dateok date9.;
    fifty  = 15*sin(var1*2*constant('pi')/28) + 2*cos(var1*1.3);
    twenty = 10*sin(var1*2*constant('pi')/28 + 1) + 2*sin(var1*0.7);
    output;
  end;
run;

proc model data = Memoire1.Meteo_sync ; 
fifty = a+b*lag(fifty)+c*lag2(fifty);
fit fifty /outresid out = Memoire1.Res_fifty(rename=(fifty=r_f50)); 
run ;
/******************** Twenty hPaN QBO ********************/

proc model data = Memoire1.Meteo_sync ; 
twenty = a+b*lag(twenty)+c*lag2(twenty);
fit twenty /outresid out = Memoire1.Res_twenty(rename=(twenty=r_t20));
run ;
quit ;
proc print data=Memoire1.Res_fifty(obs=6); run;
