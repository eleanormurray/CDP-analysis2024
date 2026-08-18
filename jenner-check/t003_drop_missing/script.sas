/* Adapted from Program_1_Data_Processing.sas (the %drop_missing macro,
 * copied verbatim below) plus a small caller. RunMacros.sas calls this
 * as `%drop_missing(&covs_all, data_in = baseline, data_out =
 * baseline_wide);` against a `baseline` dataset with dozens of binary
 * covariates (age_bin, chf, cig, ...). Here we build a small synthetic
 * `baseline` dataset with the same covariate-name shape (a handful of
 * the real covariate names from RunMacros.sas's &covs_all list) and some
 * rows carrying missing values, then call %drop_missing exactly as the
 * repo does, and print what it excluded vs kept.
 */

/*************************************************/
/*Code to drop observations with missing data for
/*relevant covariates. This should be run before */
/*creating the long-format dataset ***************/
/*************************************************/

%macro drop_missing(covs, data_in = , data_out = );
proc freq data = &data_in nlevels;
tables ID /noprint;
title 'Before exclusion of missing baseline vars';
run;

data missing;
	set &data_in;
	if nmiss(of %sysfunc(tranwrd(%sysfunc(compbl(&covs)),%str( ), %str(,))) ) then output;
run;

data &data_out;
	set &data_in;
	if nmiss(of %sysfunc(tranwrd(%sysfunc(compbl(&covs)),%str( ), %str(,))) ) then delete;
run;

proc freq data = &data_out nlevels;
tables ID /noprint;
title 'After exclusion of missing baseline vars';
run;

proc freq data = missing nlevels;
tables ID /noprint;
title 'Deleted observations';
run;
%mend drop_missing;

/* Synthetic baseline data with a subset of the real covariate names
 * from RunMacros.sas's &covs_all (age_bin, nonwhite, mi_bin, chf, cig)
 * plus a couple of intentionally-missing rows. */
data baseline;
	length ID 8 age_bin nonwhite mi_bin chf cig 8;
	input ID age_bin nonwhite mi_bin chf cig;
	datalines;
1 1 0 0 1 0
2 0 1 0 0 1
3 1 0 . 1 0
4 0 0 1 0 .
5 1 1 0 0 0
6 0 0 0 1 1
;
run;

%let covs_demo = age_bin nonwhite mi_bin chf cig;

%drop_missing(&covs_demo, data_in = baseline, data_out = baseline_wide);

proc print data = baseline_wide;
	title 'baseline_wide: rows retained after %drop_missing';
run;
