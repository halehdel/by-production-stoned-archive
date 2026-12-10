$ontext
Out-of-sample predictive power of environmental frontier- Convex framework
=================================================================================
Step 2. Extract the training inputs and the fitted model outputs:
    b_hat_i = k_hat^(CNLS)(x_i^P)

Step 3. Apply the lower-bound (minimum extrapolation) functions to predict
    outputs for the test observations.


environmental function, lower bound at a test input x:following to (Theorem 3.2 of Kuosmanen & Kortelainen (2012))

 k_min^CNLS(x^P) = max{ sum_i lambda_i * k_hat^CNLS(x^P_im)  |
                             sum_i lambda_i * xp_im >= x^P  ,
                             sum_i lambda_i = 1, lambda_i >= 0, i in I_train }

so each test prediction is obtained by solving one DEA-type linear
      program.


$offtext

Sets
  i  "training observations" / DMU01*DMU282 /
  h  "testing observations"  / DMU01*DMU141 /
  j  "inputs & output"       / XP1, Bhat /

 XP(j)                  "inputs"          / XP1 /
 Bhat(j)                 "output"          / Bhat /
 P(h);


Alias(h, DMU);

Parameters Result;

Table data(i,j) the train data
$call =xls2gms r=SHEET1!A1:C283 i=E:\Data\training_DEA_T2.xlsx o=training_FDH_T2.inc
$include training_FDH_T2.inc
;
Table DD(h,j) the test data
$call =xls2gms r=SHEET1!A1:C142 i=E:\Data\testing_DEA_T2.xlsx o=testing_DEA_T2.inc
$include testing_DEA_T2.inc
;
Display data, DD;
Variables
lambda(h,i)
  k_min_hat  ;
Positive variable
lambda(h,i)


Equations
  objective_DEA(h) "objective function: maximize weighted output of training DMUs"
  input_constraints(h, XP) "input constraints: weighted inputs of training <= test input"
  sum_lambda(h)    "sum of lambda equals 1";

objective_DEA(P).. k_min_hat =e= sum(i, lambda(P,i) * data(i,'Bhat'));

input_constraints(P, XP).. sum(i, lambda(P,i) * data(i, XP)) =g= DD(P, XP);

sum_lambda(P).. sum(i, lambda(P,i)) =e= 1;

Model DEA_model /all/;

loop(DMU,

  P(DMU)=Yes;

      Solve DEA_model using LP minimizing k_min_hat;
      Result(DMU,'K_Min_Hat')=Round(k_min_hat.l,4);

  P(DMU)=No;

);


Execute_unload 'testing_DEA_T2.GDX' Result

Execute 'GDXXRW.exe I=testing_DEA_T2.gdx O=E:\Data\testing_DEA_T2.xlsx Acronyms =1 par=Result rng=kmin!A1'

Execute '=shellExecute E:\Data\testing_DEA_T2.xlsx ';
