/* Adapted from 31_sas_macro.sas. In the source, %macro print references a
   dataset (score_data_nrw) that the script never actually creates, and
   %data_info is only ever expanded inside a single-quoted title string
   (so it never runs as a macro call either) -- as written, neither macro
   is exercised. To genuinely test both, this bundle (a) builds
   score_data_nrw with a small inline DATALINES step so %print has real
   data to work with, and (b) calls %print once. The
   `proc import datafile=... DBMS=xlsx` cloud-folder read that feeds
   `proc means` is replaced with an inline DATALINES step carrying the
   same score1 column the source's PROC MEANS reads. Both %macro bodies
   and every other statement are unmodified. */

/* a. macro variables */

%let state = NRW;
title 'data for &state';

/* mock data for %print's dataset reference (not created upstream) */
data score_data_nrw;
	input stu_id score1;
	datalines;
1 88
2 91
3 76
4 95
;
run;

/* b. macros */
%macro print;
	proc print data = score_data_nrw;
	title 'input data';
	run;
%mend print;

%print

%macro data_info;
	score_data_nrw
%mend data_info;

title 'score means form %data_info';

data score_data;
	input stu_id score1;
	datalines;
1 88
2 91
3 76
4 95
5 82
;
run;

%let score_yt = score1;

proc means data = score_data  MAXDEC = 1 n max min mean;
var &score_yt;
title 'mean for &score_yt';
run;
