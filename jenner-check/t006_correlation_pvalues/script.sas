/* Adapted from Correlation_HeatMap.sas. The repo's script loads a
 * real cohort dataset via `libname ra` + `set ra.cdp_binary`, sorts
 * its columns alphabetically via `dictionary.columns`, then runs
 * `proc corr ... FISHER` with `ods output FisherPearsonCorr = CorrList`
 * over all numeric variables, and tabulates how many variable pairs
 * are significantly correlated. Here we swap the external libname for
 * a small synthetic dataset with a handful of the repo's real binary
 * covariate names (age_bin, chf, cig, mi_bin -- from RunMacros.sas's
 * &covs_all), keep the dictionary.columns sort and PROC CORR FISHER +
 * ODS OUTPUT steps unmodified, and print the correlation list the way
 * the repo's own downstream PROC FREQ steps consume it. The repo's
 * ODS graphics / PROC TEMPLATE heatmap rendering (which writes JPGs to
 * a local path) is left out of this bundle -- the analytical content
 * this bundle exercises is the correlation computation and ODS OUTPUT
 * capture that feeds it.
 */

data cdp;
	length ID age_bin chf cig mi_bin 8;
	input ID age_bin chf cig mi_bin;
	datalines;
1 1 0 0 1
2 0 1 1 0
3 1 0 0 0
4 0 0 1 1
5 1 1 0 0
6 0 0 0 1
7 1 1 1 0
8 0 0 0 0
9 1 0 1 1
10 0 1 0 0
11 1 1 0 1
12 0 0 1 0
;
run;

/*Sort variables by name alphabetically*/
proc sql noprint;
select name into :vars separated by ' '
from dictionary.columns
where libname eq 'WORK' and memname eq 'CDP'
order by name
;
quit;
run;

data cdp;
retain &vars;
set cdp;
run;

/*Run all pair-wise correlations*/
proc corr data=cdp FISHER;  /* FISHER ==> list of Pearson correlations */
   var _numeric_;
   ods output FisherPearsonCorr = CorrList;   /*Put the correlations in a data set */
run;

proc sort data = CorrList;
	by descending Corr;
run;

proc print data = CorrList;
	var Var WithVar NObs Corr;
	title 'Pairwise correlations among CDP covariates, sorted strongest to weakest';
run;
