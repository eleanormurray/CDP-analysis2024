/* Adapted from Arrow_summary.sas (the %noboot macro's per-dataset body,
 * copied close to verbatim below) plus the $namelabels format from
 * CDP_namelabels_format.sas. The repo's %noboot macro loops over 13
 * Tetrad-algorithm output datasets (PC_0tier, FCI_3tier, GRasp_bic_0tier,
 * ...) that already exist in the SAS session, fixes a known casing typo
 * in one node's name, sorts each by node_1/node_2 with the $namelabels
 * format applied, then PROC PRINTs the edges touching the outcome
 * (`dth5`) or the exposure (`Adhx15Bin`), split into "arrows out" and
 * "arrows in", redirecting each PROC PRINT to an RTF file via PROC
 * PRINTTO. Here we adapt the body of one loop iteration (the file-list
 * indirection and PROC PRINTTO redirect don't apply outside a real SAS
 * session with a filesystem) against a small synthetic edge-list
 * dataset shaped like one of the repo's real Tetrad outputs, printing
 * to the normal listing instead of an RTF file.
 */

/*Variable name label formats*/
PROC FORMAT;
    VALUE $namelabels
	"ACI" = "Acute coronary insuff."
	"AP" = "Angina pectoris"
	"Adhx15Bin" = "Adherence"
	"CHF" = " Congestive heart failure"
	"CIG" = "Smoking"
	"DIG" = "Digitalis"
	"IRK" = "Risk group"
	"age_bin" = "Age"
	"dth5" = "Death"
	"mi_bin" = "Prior heart attacks"
	"nonwhite" = "Race"
    ;
RUN;

/* Synthetic stand-in for one of the repo's 13 Tetrad-algorithm output
 * datasets (e.g. PC_0tier): a node_1/node_2 edge list, including the
 * lowercase "Adhx15bin" typo the macro corrects (the real cohort's
 * variable is "Adhx15Bin", but some upstream Tetrad exports emit it
 * lowercase -- the macro's two `if node_1/node_2 = "Adhx15bin"` lines
 * fix this before sorting). */
data PC_0tier;
	length node_1 node_2 $25;
	input node_1 $ node_2 $;
	datalines;
dth5 Adhx15bin
CIG dth5
mi_bin dth5
age_bin CHF
IRK nonwhite
Adhx15bin DIG
;
run;

data PC_0tier;
	set PC_0tier;
		if node_1 = "Adhx15bin" then node_1 = "Adhx15Bin";
		if node_2 = "Adhx15bin" then node_2 = "Adhx15Bin";
	run;

proc sort data = PC_0tier;
	by node_1 node_2;
	format node_1 $namelabels. node_2 $namelabels.;
run;

proc print data = PC_0tier;
	where node_1 = "dth5" or node_1 = "Adhx15Bin" ;
	var node_1 node_2;
	title1 "PC_0tier";
	title2 "arrows out";
	format node_1 $namelabels. node_2 $namelabels.;
run;

proc print data = PC_0tier;
	where node_2 = "dth5" or node_2 = "Adhx15Bin" ;
	var node_1 node_2;
	title1 "PC_0tier";
	title2 "arrows in";
	format node_1 $namelabels. node_2 $namelabels.;
run;
