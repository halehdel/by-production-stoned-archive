$onText
File    : CNLS_environmental_frontier_T2.gms
Folder  : code/convex_by_production/environmental_frontier_T2/
Paper   : Delnava, H., Kerstens, K., Kuosmanen, T. and Shen, Z. (2026),
          "Semi-parametric Estimation of Convex and Nonconvex By-Production
          Technologies"
Purpose : Convex environmental frontier (T2) estimated by CNLS (monotone,
          convex): the bad output is regressed on the polluting inputs.
Author  : Haleh Delnava

Solver  : GAMS 24.4.6; default QCP solver is CPLEX.
Note: We activate const4 under deterministic case.
$offText

Sets
   i    'Units'
   j    'inputs and bad outputs'
   XP(J) 'inputs'
   B(J) 'bad output';

Alias (I,H);

Parameters Data(I,J),Result1,Result2
$Call 'Gdxxrw I=E:\Data\Data_re.xlsx skipempty=0 trace=2 index=Index!A1'
$gdxin Data_re.gdx
$Load I J XP  B Data
Display I, J, XP, B, Data

Variables
        z
        C        "shadow price of polluting Inputs "
        alpha    "intercept"
        E(i)     "Error term"
        Mid(i)   "Midle Variable";
Positive variables
C(i,XP);
Equations
       SE
       Const1(i)
       Const2(i,h)
       Const3(i)
*       Const4(i)
;

SE           ..   z=e=Sum(i,E(i)*E(i));
Const1(i)    ..   E(i)=E=(sum(B,Data(i,B)))-(Mid(i));
Const2(i,h)  ..   Alpha(i)+Sum(XP,Data(i,XP)*C(i,XP))=G=alpha(h)+Sum(XP,Data(i,XP)*C(h,XP));
Const3(i)    ..   Mid(i)=E=Alpha(i)+Sum(XP,C(i,XP)*Data(i,XP));
*Const4(i)   ..   E(i)=G=0;
Model re_CNLS/ ALL/ ;


SOLVE re_CNLS using QCP minimizing z;
Result1(i,'b-hat')=Mid.l(i);
Result2(i,'error')=e.l(i);


Execute_unload 'Data_re.GDX' Result1, Result2
Execute 'GDXXRW.exe I=Data_re.gdx O=E:\Data\Data_re.xlsx Acronyms =1 par=Result1 rng=CNLS_re!A1'
Execute 'GDXXRW.exe I=Data_re.gdx O=E:\Data\Data_re.xlsx Acronyms =1 par=Result2 rng=CNLS_re!D1'
Execute '=shellExecute E:\Data\Data_re.xlsx ';









