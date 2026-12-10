$ontext
Out-of-sample predictive power of economic frontier- Nonconvex framework
=================================================================================
Step 2. Extract the training inputs and the fitted model outputs:
    y_hat_i = g_hat^(INLS)(x_i)

Step 3. Apply the lower-bound (minimum extrapolation) functions to predict
    outputs for the test observations.


Economic function, lower bound at a test input x:following (Theorem 3.2 of Kuosmanen & Kortelainen (2012))

 g_min^INLS(x) = max{ sum_i lambda_i * g_hat^INLS(x_im)  |
                             x >= sum_i lambda_i * x_im,
                             sum_i lambda_i >= 0, lambda_i = {0,1}, i in I_train }

so each test prediction is obtained by solving one FDH-type MIP program.

$offtext




Sets
  i  "training observations" / DMU01*DMU282 /
  h  "testing observations"  / DMU01*DMU141 /
  j  "inputs & output"       / X1, X2, X3, X4, Yhat /

 X(j)                  "inputs"          / X1, X2, X3, X4/
 Yhat(j)                 "output"          / Yhat /
 P(h);


Alias(h, DMU);

Parameters Result;

Table data(i,j) the train data
$call =xls2gms r=SHEET1!A1:F283 i=E:\Data\training_FDH_T1.xlsx o=training_FDH_T1.inc
$include training_FDH_T1.inc
;
Table DD(h,j) the test data
$call =xls2gms r=SHEET1!A1:F142 i=E:\Data\testing_FDH_T1.xlsx o=testing_FDH_T1.inc
$include testing_FDH_T1.inc
;
Display data, DD;
Variables
lambda(h,i)
  g_min_hat  ;
Binary variable
lambda(h,i)


Equations
  objective_FDH(h) "objective function: maximize weighted output of training DMUs"
  input_constraints(h, X) "input constraints: weighted inputs of training <= test input"
  sum_lambda(h)    "sum of lambda equals 1";

objective_FDH(P).. g_min_hat =e= sum(i, lambda(P,i) * data(i,'Yhat'));

input_constraints(P, X).. sum(i, lambda(P,i) * data(i, X)) =l= DD(P, X);

sum_lambda(P).. sum(i, lambda(P,i)) =e= 1;

Model FDH_model /all/;

loop(DMU,

  P(DMU)=Yes;

      Solve FDH_model using MIP maximizing g_min_hat;
      Result(DMU,'G_Min_Hat')=Round(g_min_hat.l,4);

  P(DMU)=No;

);


Execute_unload 'testing_FDH_T1.GDX' Result

Execute 'GDXXRW.exe I=testing_FDH_T1.gdx O=E:\Data\testing_FDH_T1.xlsx Acronyms =1 par=Result rng=gmin!A1'

Execute '=shellExecute E:\Data\testing_FDH_T1.xlsx ';
