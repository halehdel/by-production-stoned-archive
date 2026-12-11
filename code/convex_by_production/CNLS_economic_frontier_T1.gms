
$onText
File    : CNLS_economic_frontier_T1.gms
Folder  : code/convex_by_production/economic_frontier_T1/
Paper   : Delnava, H., Kerstens, K., Kuosmanen, T. and Shen, Z. (2026),
          "Semi-parametric Estimation of Convex and Nonconvex By-Production
          Technologies"
Purpose : Convex economic frontier (T1) estimated by CNLS (monotone, concave).
Author  : Haleh Delnava
Input   : Data_BP.xlsx (sheet Index); results are written to sheet CNLS_BP.
          Change the path E:\Data\ to your own folder.
Solver  : GAMS 24.4.6; default QCP solver is CPLEX.
Note: We activate const4 under deterministic case.
$offText

Sets

   i    'Units'
   j    'inputs and outputs'
   X(J) 'inputs'
   Y(J) 'good output';

Alias (I,H);
Parameters Data(I,J),Result1,Result2

$Call 'Gdxxrw I=E:\Data\Data_BP.xlsx skipempty=0 trace=2 index=Index!A1'
$gdxin Data_BP.gdx
$Load I J X  Y Data
Display I, J, X, Y, Data

Variables
        z
        W        "shadow price of Inputs "
        alpha    "intercept"
        E(i)     "Error term"
        Mid(i)   "Midle Variable"
;
Positive variables
w(i,X);
Equations
       SE
       Const1(i)
       Const2(i,h)
       Const3(i) 
     * Const4(i) ;

SE           ..  z=e=Sum(i,E(i)*E(i));
Const1(i)    .. E(i)=E=(sum(Y,Data(i,Y)))-(Mid(i));
Const2(i,h)  ..   Alpha(i)+Sum(X,Data(i,X)*W(i,X))=L=alpha(h)+Sum(X,Data(i,X)*W(h,X));
Const3(i)    ..   Mid(i)=E=Alpha(i)+Sum(X,W(i,X)*Data(i,X));
Const4(i)     .. E(i)=L=0;

Model CNLS/ ALL/ ;
SOLVE CNLS using QCP Minimizing z;




Result1(i,'y-hat-CNLS')=Mid.l(i);
Result2(i,'error_term')=e.l(i);

Execute_unload 'Data_BP.GDX' Result1, Result2
Execute 'GDXXRW.exe I=Data_BP.gdx O=E:\Data\Data_BP.xlsx Acronyms =1 par=Result1 rng=CNLS_BP!A1'
Execute 'GDXXRW.exe I=Data_BP.gdx O=E:\Data\Data_BP.xlsx Acronyms =1 par=Result2 rng=CNLS_BP!F1'
Execute '=shellExecute E:\Data\Data_BP.xlsx ';







