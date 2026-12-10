$ontext
Out-of-sample predictive power of economic frontier- Convex framework
=================================================================================
Step 2. Extract the training inputs and the fitted model outputs:
    y_hat_i = g_hat^(CNLS)(x_i)

Step 3. Apply the lower-bound (minimum extrapolation) functions to predict
    outputs for the test observations.


Economic function, lower bound at a test input x: (Theorem 3.2 of Kuosmanen & Kortelainen (2012))

 g_min^CNLS(x) = max{ sum_i lambda_i * g_hat^CNLS(x_im)  |
                             x >= sum_i lambda_i * x_im,
                             sum_i lambda_i = 1, lambda_i >= 0, i in I_train }

so each test prediction is obtained by solving one DEA-type linear
      program.

$offtext

Sets
  i  "training observations" / DMU01*DMU282 /
  h  "testing observations"  / DMU01*DMU141 /
  j  "inputs & output"       / X1, X2, X3, X4, Yhat /

 X(j)   "inputs"  / X1, X2, X3, X4/
Yhat(j) "output"  / Yhat /

P(h);


Alias(h, DMU);

Parameters Result;

Table data(i,j) the train data
$call =xls2gms r=SHEET1!A1:F283 i=E:\Data\training_DEA_T1.xlsx o=training_DEA_T1.inc
$include training_DEA_T1.inc
;
Table DD(h,j) the test data
$call =xls2gms r=SHEET1!A1:F142 i=E:\Data\testing_DEA_T1.xlsx o=testing_DEA_T1.inc
$include testing_DEA_T1.inc
;
Display data, DD;
Variables
lambda(h,i)
  g_min_hat  ;
Positive variable
lambda(h,i)


Equations
objective_DEA
input_constraints
sum_lambda(h)    ;


objective_DEA(P).. g_min_hat =e= sum(i, lambda(P,i) * data(i,'Yhat'));

input_constraints(P, X).. sum(i, lambda(P,i) * data(i, X)) =l= DD(P, X);

sum_lambda(P).. sum(i, lambda(P,i)) =e= 1;

Model DEA_model /all/;

loop(DMU,

  P(DMU)=Yes;

      Solve DEA_model using LP maximizing g_min_hat;
      Result(DMU,'G_Min_Hat')=Round(g_min_hat.l,4);

  P(DMU)=No;

);


Execute_unload 'testing_DEA_T1.GDX' Result

Execute 'GDXXRW.exe I=testing_DEA_T1.gdx O=E:\Data\testing_DEA_T1.xlsx Acronyms =1 par=Result rng=gmin!A1'

Execute '=shellExecute E:\Data\testing_DEA_T1.xlsx ';
