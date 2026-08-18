/* Adapted from Program3.sas (the %partB_unadjusted macro, copied
 * verbatim below). RunMacros.sas calls it as:
 *   %partB_unadjusted(outdest=, inset=baseline_wide,
 *                      titlemain=..., nboot=&nboot, lib=work);
 * against the real cohort's binary adherence (adhx15bin) and death
 * (dth5) indicators. Here we build a small synthetic dataset with the
 * same two binary columns and call the macro exactly as RunMacros.sas
 * does, printing the resulting PROC FREQ risk-difference table (the
 * macro's PROC PRINTTO redirect is dropped since there's no file
 * system to redirect to in this sandbox — the FREQ output goes to the
 * normal listing instead).
 */

%macro partB_unadjusted(outdest = , inset = , titlemain = , nboot=, lib=);
%let rawdata = &lib..&inset;

/******a. Unadjusted*********************/
title &titlemain;

/*Tabulate Unadjusted Probabilities*/

proc freq data = &rawdata;

	tables adhx15bin*dth5 / nopercent nocol cl binomial riskdiff;
run;


%mend partB_unadjusted;

/* Synthetic baseline_wide data with the two binary columns
 * %partB_unadjusted tabulates: adhx15bin (adherence indicator) and
 * dth5 (5-year death indicator), matching the shape used throughout
 * Program_1_Data_Processing.sas and RunMacros.sas. */
data baseline_wide;
	length ID 8 adhx15bin dth5 8;
	input ID adhx15bin dth5;
	datalines;
1 0 0
2 0 1
3 1 0
4 1 0
5 0 1
6 1 1
7 0 0
8 1 0
9 0 1
10 1 0
;
run;

%partB_unadjusted(outdest = , inset = baseline_wide,
	titlemain = "Unadjusted, synthetic sample, adherence vs. death",
	nboot = 0, lib = work);
