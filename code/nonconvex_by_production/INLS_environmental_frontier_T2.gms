$onText
File    : INLS_environmental_frontier_T2.gms
Folder  : code/nonconvex_by_production/environmental_frontier_T2/
Paper   : Delnava, H., Kerstens, K., Kuosmanen, T. and Shen, Z. (2026),
          "Semi-parametric Estimation of Convex and Nonconvex By-Production
          Technologies"

Author  : Haleh Delnava

Solver  : GAMS 24.4.6; default MIQCP solver is CPLEX.
note: in deterministic case we activate const 3
$offText

Sets

   i    'Units'
   j    'inputs and outputs'
   XP(J) 'inputs'
   B(J) 'bad output';

Alias (I,H);
Parameters Data(I,J),P(i,h),Result1,Result2
$Call 'Gdxxrw I=E:\Data\Data_re.xlsx skipempty=0 trace=2 index=Index!A1'
$gdxin Data_re.gdx
$Load I J XP  B Data
Display I, J, XP, B, Data;

P(I,H)$(Smax(XP,Data(I,XP)-Data(H,XP)) LE 0)=1;
Display P;

Variables
        z
       alpha   "coefficient"
        E(i)   "Error term"
        Mid(i) "Midle Variable";

Positive variables
alpha(i);

Equations
       SE
       Const1(i)
       Const2(i,h)
*       Const3(i)
;

SE           ..  z=e=Sum(i,E(i)*E(i));
Const1(i)    .. E(i)=E=(sum(B,Data(i,B)))-Alpha(I) ;
Const2(i,h)  .. P(I,H)*Alpha(I)=l= P(I,H)*Alpha(H);
*Const3(i)    ..  E(i)=G=0;
model INLS_re/ ALL/ ;

SOLVE INLS_re using MIQCP minimizing z;


Result1(i,'residual')=E.l(i);
Result2(i,'alpha_NC')=alpha.l(i);

Execute_unload 'Data_re.GDX' Result1,Result2

Execute 'GDXXRW.exe I=Data_re.gdx O=E:\Data\Data_re.xlsx Acronyms =1 par=Result1 rng=INLS_re!A1'
Execute 'GDXXRW.exe I=Data_re.gdx O=E:\Data\Data_re.xlsx Acronyms =1 par=Result2 rng=INLS_re!E1'
Execute '=shellExecute E:\Data\Data_re.xlsx ';






