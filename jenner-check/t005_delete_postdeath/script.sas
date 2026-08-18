/* Adapted from Program_1_Data_Processing.sas (the %delete_postDeath
 * macro, copied verbatim below). RunMacros.sas calls it as
 * `%delete_postDeath(data = baseline_ag);` right after %longdata builds
 * the long-format (one row per follow-up visit) dataset, to drop rows
 * for visits after a subject's recorded death. Here we build a small
 * synthetic long-format dataset with the same `death` indicator column
 * (0/1/missing, matching the values %longdata assigns) and call the
 * macro exactly as RunMacros.sas does.
 */

%macro delete_postDeath(data = );
PROC FREQ DATA =  &data;
TABLES DEATH / LIST MISSING;
RUN;
proc freq data =  &data nlevels;
tables ID /noprint;
title 'Before exclusion of post-death time-points';
run;

data &data;
	set &data;
	if death ne . then output;
run;

PROC FREQ DATA =  &data;
TABLES DEATH / LIST MISSING;
RUN;

proc freq data =  &data nlevels;
tables ID /noprint;
title 'After exclusion of post-death time-points';
title2 'Number of IDs should match pre-exclusion value';
run;
%mend;

/* Synthetic long-format follow-up data: one row per subject per visit,
 * `death` in {0,1,.} matching what %longdata's post-death logic
 * produces (death=. once a subject has passed their post-death cutoff,
 * per the comments in Program_1_Data_Processing.sas's %longdata). */
data baseline_ag;
	length ID visit death 8;
	input ID visit death;
	datalines;
1 0 0
1 1 0
1 2 1
1 3 .
1 4 .
2 0 0
2 1 0
2 2 0
3 0 0
3 1 1
3 2 .
;
run;

%delete_postDeath(data = baseline_ag);

proc print data = baseline_ag;
	title 'baseline_ag: rows retained after delete_postDeath';
run;
