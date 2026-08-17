/* Adapted from Exam 2/Anannya_Chatterjee_11463884/Exam 2.sas (Question 3, Exercise 7.2 - multiplicative decomposition).
   One fix applied: the source compares the numeric CenteredMV to the character
   literal "." (line ~60); switched to the numeric missing-value test (= .) so
   the seasonal-index / trend chain the student built (steps 5-9) has data to
   run on, matching what the surrounding numeric logic clearly intends. */
data OLsalesdata;
input sales;
datalines;
20
25
35
44
28
29
43
48
24
37
39
56
.
.
.
.
;
proc print data=OLSalesData;
title "data=Oligopoly Sales Data";
run;


/* STEP 2 */

Data SalesData_MovingAverage;
Set OLSalesData;
Array SalesLag {4} SalLag0-SalLag3;
SalesLag{1} = Sales;
do i = 2 to 4;
  SalesLag{i} = Lag(SalesLag{i-1});/*note Lag is a SAS function*/
end;
MovingAverage = 0;
do i = 1 to 4;
  MovingAverage = MovingAverage + SalesLag{i};
end;
MovingAverage = MovingAverage/4;
CenteredMV = (MovingAverage + Lag(MovingAverage))/2;
Drop i; 
proc print data = SalesData_MovingAverage;
title "data = Oligopoly SalesData_MovingAverage";
run;


/* STEP 3 */

Data SalesData_MovingAverage;
Set SalesData_MovingAverage;
Keep CenteredMV;
If _N_ <=2 then delete;
proc print data = SalesData_MovingAverage;
title "Updated";
run;

Data SalesData_SeasonalIndex;
Set SalesData_MovingAverage; Set OLSalesData;
If CenteredMV = . then SeasonalIndexInitial = 0;
Else SeasonalIndexInitial = Sales/CenteredMV;
proc print data = SalesData_SeasonalIndex;
title "data = Oligopoly SalesData_SeasonalIndex";


/* STEP 4 */

Data SalesData_SeasonalIndex;
set SalesData_SeasonalIndex end=myEOF;
Array SeasonalIndex {4} SeasIndex1-SeasIndex4;
Retain SeasIndex1-SeasIndex4 0;
Time = _N_;
Do i = 1 to 4;
   If Mod(Time, 4)= i then SeasonalIndex{i} = (SeasonalIndex{i} + SeasonalIndexInitial);   
end;
If Mod(Time, 4)= 0 then SeasIndex4 = (SeasIndex4 + SeasonalIndexInitial);
/*  Get average on next set of lines */ 
If myEOF then do;
  sum_of_indices =0;
  Do i = 1 to 4;
     SeasonalIndex{i} = SeasonalIndex{i}/ 3; 
     sum_of_indices = sum_of_indices + SeasonalIndex{i}; 
  End;
End;
/**Only keep last line**/
If ~myEOF then delete;
Keep sum_of_indices SeasIndex1-SeasIndex4 ;
run;

proc print data = SalesData_SeasonalIndex;
var sum_of_indices SeasIndex1-SeasIndex4;
title "Seasonal Indexes";
run;


/* STEP 5 */

Data DeseasonalizedData;
If _N_ =1 then Set SalesData_SeasonalIndex;  Set OLSalesData;
Array SeasonalIndex {4} SeasIndex1-SeasIndex4;
Time = _N_; 
Do i = 1 to 4;
   If Mod(Time, 4)= i then SeasonalEffect  = SeasonalIndex{i};  
end;
If Mod(Time, 4)= 0 then SeasonalEffect  = SeasonalIndex{4};  
DeseasonalizedSales = Sales/SeasonalEffect;
Keep  Time DeseasonalizedSales Sales SeasonalEffect;
proc print data = DeseasonalizedData;
title "Deseasonalized Data";


/* STEP 6 */

Proc Reg data=DeseasonalizedData;
model DeseasonalizedSales  = Time ;
output out=tempfile p=Trend;
title "Deseasonalized Oligopoly Sales regressed on Time";

proc print data = tempfile;
title "Predicted DeseasonalizedSales - Trend ";


/* STEP 7 */

Data Cyclical;
Set tempfile;
CyclicalInitial = DeseasonalizedSales /Trend;


Data Cyclical;
Set Cyclical;
Array CyclicalLag {3} CyclicalLag1-CyclicalLag3;
CyclicalLag{1} = CyclicalInitial;
do i = 2 to 3;
  CyclicalLag{i} = Lag(CyclicalLag{i-1});/*note Lag is a SAS function*/
end;
CycMovingAverage = 0;
do i = 1 to 3;
  CycMovingAverage = CycMovingAverage + CyclicalLag{i};
end;
CycMovingAverage = CycMovingAverage/3;
Keep CycMovingAverage;
If _N_ = 1 then delete;
Drop i; 
proc print data = Cyclical;
title "data = Cyclical";
run;


/* STEP 8 */

Data Decomposition;
Set tempfile; Set Cyclical;
Irreg = Sales/(SeasonalEffect*Trend*CycMovingAverage);

proc print data = Decomposition;
Title "Decomposition";
 Run;


/* STEP 9 */
Proc Reg data=DeseasonalizedData;
	model DeseasonalizedSales  = Time / cli clm;
	run;
proc forecast data = DeseasonalizedData lead=4 out=prediction;
var Sales;
run;

proc print data=prediction;
title "Sales forecasts for each of the quater of year 4 based on Multiplicative Decomposition";
run;
