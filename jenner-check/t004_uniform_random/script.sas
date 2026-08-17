/* Adapted from Exam 2/Anannya_Chatterjee_11463884/Exam 2.sas (Question 1) */
%let NObs = 48;
data Unif(keep=u x k n m);
call streaminit(123);
a = -1; b = 1;
Min = 5; Max = 10;
do i = 1 to &NObs;
   u = rand("Uniform");            /* decimal values in (0,1)    */
   x = a + (b-a)*u;                /* decimal values (a,b)       */
   k = ceil( Max*u );              /* integer values in 1..Max   */
   n = floor( (1+Max)*u );         /* integer values in 0..Max   */
   m = min + floor((1+Max-Min)*u); /* integer values in Min..Max */
   output;
end;
run;

proc univariate data=Unif;
var u x;
histogram u/ endpoints=0 to 1 by 0.05;
histogram x/ endpoints=-1 to 1 by 0.1;
run;

proc freq data=Unif;
tables k n m / chisq;
run;
