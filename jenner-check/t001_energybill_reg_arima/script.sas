/* Adapted from Exam 2/Anannya_Chatterjee_11463884/Exam 2.sas (Exercise 6.4c-6.4d) */
data energybill;
input y t;
datalines;
344.39 1
246.63 2
131.53 3
288.87 4
313.45 5
189.76 6
179.10 7
221.10 8
246.84 9
209.00 10
51.21 11
133.89 12
277.01 13
197.98 14
50.68 15
218.08 16
365.10 17
207.51 18
54.63 19
214.09 20
267.00 21
230.28 22
230.32 23
426.41 24
467.06 25
306.03 26
253.23 27
279.46 28
336.56 29
196.67 30
152.15 31
319.67 32
440.00 33
315.04 34
216.42 35
339.78 36
434.66 37
399.66 38
330.80 39
539.78 40
. 41
. 42
. 43
. 44
;
run;

data ebill3;
      set energybill;
      if mod(t,4)=1 then Q1=1; else Q1=0;
      if mod(t,4)=2 then Q2=1; else Q2=0;
      if mod(t,4)=3 then Q3=1; else Q3=0;
      timesq=t**2;
run;

proc reg data = work.ebill3;
      model y = t timesq  Q1 Q2 Q3/CLM CLI clb DW;
run;
quit;

/* 6.4d: ARIMA analysis with transfer-function inputs
   (CROSSCORR= below; the source script spelled it CROSSCOR=, which SAS 9.4
   ARIMA documentation does not recognize as a valid option name) */
proc arima data = work.ebill3;
	identify var = y
	crosscorr = (t timesq Q1 Q2 Q3 ) noprint;
	estimate input = (t timesq Q1 Q2 Q3 ) p=(1) printall plot;
	forecast lead = 4 out = work.fcast1;
run;

data fcast2;
	set work.fcast1;
	Forecasty = Exp(Forecast);
	L95CI = Exp(L95);
	U95CI = Exp(U95);
run;

proc print data = work.fcast2;
	var Forecasty L95CI U95CI;
run;
