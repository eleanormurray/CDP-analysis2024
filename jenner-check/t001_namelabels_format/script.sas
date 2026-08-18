/* Adapted from CDP_namelabels_format.sas (unmodified PROC FORMAT block) +
 * a small PROC PRINT/PROC FREQ that exercises the format the way
 * Arrow_summary.sas and Correlation_HeatMap.sas apply it to node names
 * (e.g. `format node_1 $namelabels.`). The format block itself is copied
 * verbatim from the repo; only the demonstration data step + procs below
 * it are new, built to exercise the format against a small sample of the
 * node codes it actually maps.
 */

/*Variable name label formats*/
PROC FORMAT;
    VALUE $namelabels
	"ACI" = "Acute coronary insuff."
	"AP" = "Angina pectoris"
	"Adhx15Bin" = "Adherence"
	"AntiArr" = "Antiarrhythmic meds."
	"AntiHyp" = "Antihypertensive meds."
	"AnyQQS" = "Q/QS pattern"
	"AnySTDep" = "ST depression"
	"AnyTwave" = "T-wave"
	"CHF" = " Congestive heart failure"
	"CIG" = "Smoking"
	"CardioM" = "Cardiomegaly"
	"DIG" = "Digitalis"
	"DIUR" = "Diuretics"
	"FVEB" = "Premature ventricular beats"
	"HiBili" = "Bilirubin"
	"HiDiasBP" = "Diastolic BP"
	"HiFastGluc" = "Fasting glucose"
	"HiHeart" = "Heart rate"
	"HiHemat" = "Hematocrit"
	"HiNeut" = "Neutrophils"
	"HiOneGluc" = "One-hour glucose"
	"HiPlasUrea" = "Urea nitrogen"
	"HiSerAlk" = "Alkaline phosphatase"
	"HiSerChol" = "Cholesterol"
	"HiSerTrigly" = "Triglycerides"
	"HiSerUric" = "Uric acid"
	"HiSysBP" = "Systolic BP"
	"HiWhiteCell" = "White cell count"
	"IC" = "Int. claudication"
	"ICIA" = "Int. cerebral ischemic attack"
	"INACT" = "Physical activity"
	"IRK" = "Risk group"
	"NIHA_bin1" = "NYHA functional class"
	"OralHyp" = "Hypoglycemic meds."
	"STElev" = "ST elevation"
	"VCD" = "Ventricular conduction defect"
	"age_bin" = "Age"
	"dth5" = "Death"
	"mi_bin" = "Prior heart attacks"
	"nonwhite" = "Race"
	"rbw_bin" = "Weight"
    ;
RUN;

/* Demonstration: apply $namelabels the way Arrow_summary.sas does,
 * formatting a node_1/node_2 edge list the way the Tetrad bootstrap
 * post-processing macros (%noboot, %all) consume it. */
data node_edges;
	length node_1 node_2 $25;
	input node_1 $ node_2 $;
	datalines;
dth5 Adhx15Bin
Adhx15Bin CHF
CIG dth5
mi_bin dth5
age_bin HiSysBP
;
run;

proc sort data = node_edges;
	by node_1 node_2;
	format node_1 $namelabels. node_2 $namelabels.;
run;

proc print data = node_edges;
	var node_1 node_2;
	title1 "Node edges with variable-name labels applied";
	format node_1 $namelabels. node_2 $namelabels.;
run;
