/* Mock 0/1 expansion/recession table standing in for Memoire1.ER (imported from the BCDating output) */
libname memoire1 '.';
data Memoire1.ER;
  do t = 1 to 60;
    Phase_TEMP = (sin(t*2*constant('pi')/12) > 0);
    Phase_PRCP = (sin(t*2*constant('pi')/12 + 0.8) > 0);
    Phase_WDSP = (sin(t*2*constant('pi')/9) > 0);
    Phase_50   = (sin(t*2*constant('pi')/28) > 0);
    Phase_20   = (sin(t*2*constant('pi')/28 + 1) > 0);
    output;
  end;
run;

proc iml;
use Memoire1.ER; 
read ALL var {"Phase_TEMP" "Phase_PRCP" "Phase_WDSP" "Phase_50" "Phase_20"} into ER; 
close; 

/* ******************* JACCARD'S METHOD ******************* */

/* ***** For the Expansions case ***** */

Expansions=j(5,5,0); /*sets a matrix of 0, where we want to put the variance covariance Matrix of Expansions*/
do i=1 to ncol(ER);
	do j=1 to ncol(ER);
	M11=ncol(loc(ER[,i]=1 & ER[,j]=1)); /* 1 at the same time on 2 column mini, 5 column maxi */
	M01=ncol(loc(ER[,i]=0 & ER[,j]=1));
	M10=ncol(loc(ER[,i]=1 & ER[,j]=0));
	M00=ncol(loc(ER[,i]=0 & ER[,j]=0)); /* 0 at the same time on 2 column mini, 5 column maxi */
Expansions[i,j]=M11/(M01+M10+M11);
	end;
end;
print Expansions; /* Variance Covariance Matrix for Expansions */

/*STEP 4: CODE rho : rho = (PSx1Sy1 - (Psx1 * Psy1)) / (sqrt(Psx1 * Psx0) * sqrt(Psy1 * Psy0)) */

rho=j(5,5,0); /*sets a matrix of 0, where we want to put the variance covariance Matrix of Expansions*/

do i=1 to ncol(ER);	
do j=1 to ncol(ER);	
	Sx1Sy1=loc(ER[,i]=1 & ER[,j]=1);	
	Sx1=loc(ER[,i]=1);	
	Sx0=loc(ER[,i]=0);	
	Sy1=loc(ER[,j]=1);	
	Sy0=loc(ER[,j]=0);	
	PSx1Sy1=ncol(Sx1Sy1)/nrow(ER);	
	PSx1=ncol(Sx1)/nrow(ER);	
	PSx0=ncol(Sx0)/nrow(ER);	
	PSy1=ncol(Sy1)/nrow(ER);	
	PSy0=ncol(Sy0)/nrow(ER);
	rho[i,j]=(PSx1Sy1-(Psx1*Psy1))/(sqrt(Psx1*Psx0)*sqrt(Psy1*Psy0));
end;
end;
print rho;

ConcI=j(5,5,0);
do i=1 to ncol(ER);	
do j=1 to ncol(ER);	
	ConcI[i,j]=(ER[,i]`*ER[,j]+(1-ER[,i])`*(1-ER[,j]))/nrow(ER);
end;
end;
print ConcI;
quit;
