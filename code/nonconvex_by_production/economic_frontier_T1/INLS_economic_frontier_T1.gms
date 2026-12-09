$onText
File    : INLS_economic_frontier_T1.gms
Folder  : code/nonconvex_by_production/economic_frontier_T1/
Paper   : Delnava, H., Kerstens, K., Kuosmanen, T. and Shen, Z. (2026),
          "Semi-parametric Estimation of Convex and Nonconvex By-Production
          Technologies"
Author  : Haleh Delnava

Solver  : GAMS 24.4.6; default MIQCP solver is CPLEX.
Note: in deterministic case we activate const4
$offText

Sets

   i    'Units'
   j    'inputs and outputs'
   X(J) 'inputs'
   Y(J) 'good output';

Alias (I,H);

Parameter Data(I,J),P(i,h),Result1,Result2 ;
$Call 'Gdxxrw I=E:\Data\Data_BP.xlsx skipempty=0 trace=2 index=Index!A1'
$gdxin Data_BP.gdx
$Load I J X  Y Data

Display I, J, X, Y, Data ;

P(I,H)$(Smax(X,Data(I,X)-Data(H,X)) LE 0)=1;
Display P;

Variables
        z
       alpha   "coefficient"
        E(i)   "Error term"
        Mid(i) "Midle Variable";


Positive variables
alpha(i)
Equations
       SE
       Const1(i)
       Const2(i,h)
       Const3(i)
*    Const4(i)
;

SE           ..  z=e=Sum(i,E(i)*E(i));
Const1(i)    .. E(i)=E=(sum(Y,Data(i,Y)))- (Mid(i));
Const2(i,h)  .. P(I,H)*Alpha(I)=l= P(I,H)*Alpha(H);
Const3(i)    .. Mid(i)=E=Alpha(i);
*Const4(i)    ..  E(i)=L=0;

 models INLS/ ALL/ ;

SOLVE INLS using MIQCP Minimizing z;

Result1(i,'y-hat')=Mid.l(i);
Result2(i,'error')=e.l(i);
Execute_unload 'Data_BP.GDX' Result1, Result2
Execute 'GDXXRW.exe I=Data_BP.gdx O=E:\Data\Data_BP.xlsx Acronyms =1 par=Result1 rng=CNLS_T1!A1'
Execute 'GDXXRW.exe I=Data_BP.gdx O=E:\Data\Data_BP.xlsx Acronyms =1 par=Result2 rng=CNLS_T1!D1'
Execute '=shellExecute E:\Data\Data_BP.xlsx ';
