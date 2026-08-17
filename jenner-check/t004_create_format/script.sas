/* Adapted from 14_create_format.sas: the upstream script starts with
   `proc import datafile = "/folders/myfolders/Data/score_data_miss" DBMS = xlsx`
   (a SAS-Studio cloud-folder path). Substituted with an inline DATALINES step
   carrying the same score1/score2/score3/gender columns the rest of the
   script (sum/mean, custom formats) reads. Everything from `data scoredata1;`
   onward is unmodified. The `libname myfmts "/folders/myfolders/formats"`
   (another cloud path) is repointed at the bundle's own working directory
   ("."), which is writable in the Jenner sandbox. One `run;` is added after
   `proc format library=myfmts fmtlib;` to close that step before the next
   LIBNAME statement -- SAS itself treats LIBNAME as a global statement that
   doesn't require a prior RUN to be present, but Jenner's parser currently
   does; see the filed regression test. */

data scoredata0;
	input score1 score2 score3 gender $;
	datalines;
90 85 78 m
72 . 88 f
95 91 97 m
60 65 . f
88 90 92 m
55 58 62 f
100 99 98 m
40 45 50 f
;
run;

data scoredata1;
set scoredata0;
TotalScore = sum(score1, score2, score3);
AverageScore = mean(score1, score2, score3);
run;

data scoredata2;
set scoredata1;
format AverageScore 5.2;
run;

proc print data = scoredata2;
title "Permanent format for Average Score";
run;

proc print data = scoredata2;
format AverageScore 4.1;
title "Temporary format for Averagescore";
run;

/*create the user-defined formats in the temp lib*/

proc format;
	value $genderf 	'm' = 'Male'
					'f' = 'Female';
	value asgroup 	0-<60 = 'F'
					60-<70 = 'D'
					70-<80 = 'C'
					80-<90 = 'B'
					90-High = 'A'
					Other = 'Missing';

run;

proc print data = scoredata2;
	format gender $genderf. averagescore asgroup.;
	title 'results printed with user-defined formats';
run;


/*create the user-defined formats in the perm lib*/
libname myfmts ".";
proc format library = myfmts;
	value $genderf 	'm' = 'Male'
					'f' = 'Female';
	value asgroup 	0-<60 = 'F'
					60-<70 = 'D'
					70-<80 = 'C'
					80-<90 = 'B'
					90-High = 'A'
					Other = 'Missing';
run;

proc format library=myfmts fmtlib;
run;

/*use the user-defined formats in the perm lib*/
libname myfmts ".";
options fmtsearch=(myfmts work library);

proc print data = scoredata1;
	format gender $genderf. averagescore asgroup.;
run;
