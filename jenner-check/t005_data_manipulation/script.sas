/* Adapted from 18_data_manipulation.sas: the upstream script drives its
   string-function tour (SCAN/SUBSTR/TRIM/CATX/INDEX/UPCASE/LOWCASE/
   PROPCASE/TRANWRD/INT/ROUND) off three `proc import ... DBMS=xlsx` reads
   from a SAS-Studio cloud folder (chara_data, chara_data1, score_data).
   Each is substituted below with an inline DATALINES step carrying the
   same columns the rest of the script reads (full_name with ',: '
   delimiters; phone numbers, some starting '000' to exercise the
   SUBSTR-replace/INDEX branches; score1-score3). Every data step and proc
   step after each import is unmodified from the source. */

/*
SCAN(arg, n, 'delimiters')
*/

data scoredata0;
	length full_name $30;
	input full_name & $30.;
	datalines;
Doe, John: Smith
Rivera, Maria: Gomez
Chen, Wei: Lin
Okafor, Ada: Bello
;
run;

data scoredata1;
set scoredata0;
last_name = SCAN(full_name, 1, ',: '); /*3 delimiters , : and space */
first_name = SCAN(full_name, 2, ',: ');
run;

proc print data=scoredata1; run;

/*
SUBSTR(arg, pos, n)
*/

data scoredata00;
	length full_name $30 phone $10;
	input full_name & $30. phone $10.;
	datalines;
Doe, John: Smith  0004081234
Rivera, Maria: Gomez  4081235555
Chen, Wei: Lin  0004089999
Okafor, Ada: Bello  9165551212
;
run;

data scoredata01;
set scoredata00;
exchange = SUBSTR(phone, 1, 3);
run;

data scoredata2;
set scoredata01;
if exchange='000' then SUBSTR(phone, 1, 3)='408'; /*replace*/
run;

proc print data = scoredata2; run;

/*
TRIM(argument)
*/

data scoredata3;
set scoredata1;
student_name1 = trim(last_name) || ', ' || trim(first_name);
run;


/*
CATX(separator, string-1 <,...string-n>)
*/

data scoredata3;
set scoredata1;
length student_name2 $25;
student_name2 = catx(', ', last_name, first_name);
run;


/*
INDEX(source, excerpt)
*/
data scoredata4;
set scoredata00;
index_num = INDEX(phone,'408');
run;

data scoredata5;
set scoredata4;
if index_num = 1;
run;

proc print data = scoredata5;
title 'student with phone area ocde 408';
run;

/*
UPCASE(arg)
LOWCASE(arg)
PROPCASE(arg, 'delimiter(s)')
*/
data scoredata6;
set scoredata00;
full_name_up = UPCASE(full_name);
full_name_lc = LOWCASE(full_name);
full_name_pc = PROPCASE(full_name_lc, ',: ');
run;

proc print data=scoredata6; run;

/*
TRANWRD(source, target, replacement)
*/
data scoredata7;
set scoredata00;
length phone_update $10;
phone_update = TRANWRD(phone, '000', '408');
run;

/*
INT(arg)
ROUND(arg, round-off-unit)
*/

data scoredata000;
	input score1 score2 score3;
	datalines;
90 85 78
72 91 88
95 91 97
60 65 70
;
run;

data scoredata8;
set scoredata000;
average_score = MEAN(score1, score2, score3);
run;

data scoredata9;
set scoredata8;
average_int = INT(average_score);
average_round1 = ROUND(average_score, .1);
average_round2 = ROUND(average_score, .01);
run;
