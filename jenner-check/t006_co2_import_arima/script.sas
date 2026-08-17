/* Adapted from Project/CO2_old.sas — the external PROC IMPORT of
   /home/u49607241/Assignment_Tejdeep/GLB.Ts+dSST.csv is replaced with an
   inline sample of the same file (Project/GLB.Ts+dSST.csv), read with
   the same Date/CO2 column shape the script expects; sort/timeseries/
   arima logic below is unchanged from the original. */
data WORK.IMPORT3;
	infile datalines dlm=',' dsd;
	informat Date mmddyy10.;
	format Date mmddyy10.;
	input Date CO2;
	datalines;
1/1/1920,-0.23
1/2/1920,-0.23
1/3/1920,-0.08
1/4/1920,-0.26
1/5/1920,-0.27
1/6/1920,-0.36
1/7/1920,-0.32
1/8/1920,-0.25
1/9/1920,-0.2
1/10/1920,-0.27
1/11/1920,-0.27
1/12/1920,-0.44
1/1/1921,-0.03
1/2/1921,-0.19
1/3/1921,-0.23
1/4/1921,-0.29
1/5/1921,-0.29
1/6/1921,-0.28
1/7/1921,-0.15
1/8/1921,-0.24
1/9/1921,-0.17
1/10/1921,-0.03
1/11/1921,-0.13
1/12/1921,-0.17
1/1/1922,-0.34
1/2/1922,-0.44
1/3/1922,-0.13
1/4/1922,-0.24
1/5/1922,-0.33
1/6/1922,-0.33
1/7/1922,-0.25
1/8/1922,-0.31
1/9/1922,-0.32
1/10/1922,-0.32
1/11/1922,-0.14
1/12/1922,-0.18
1/1/1923,-0.29
1/2/1923,-0.37
1/3/1923,-0.35
1/4/1923,-0.4
1/5/1923,-0.34
1/6/1923,-0.26
1/7/1923,-0.3
1/8/1923,-0.3
1/9/1923,-0.28
1/10/1923,-0.11
1/11/1923,0.01
1/12/1923,-0.02
;
run;

PROC CONTENTS DATA=WORK.IMPORT3; RUN;

proc sort data=WORK.IMPORT3 out=Work.preProcessedData;
	by Date;
run;

proc timeseries data=Work.preProcessedData seasonality=12 plots=(series
		histogram cycles corr);
	id Date interval=month;
	var CO2 / accumulate=none transform=none dif=0 sdif=0;
run;

proc arima data=Work.preProcessedData plots
    (only)=(series(corr crosscorr) residual(corr normal)
		forecast(forecastonly));
	identify var=CO2(1);
	estimate p=(1 2) q=(1) method=ML;
	forecast lead=12 back=0 alpha=0.05 id=Date interval=month;
	outlier;
	run;
quit;
