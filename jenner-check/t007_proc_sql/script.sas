/* Adapted from 32_proc_sql.sas: the upstream script drives its PROC SQL
   tour (CREATE TABLE AS SELECT, WHERE, INNER/WHERE/LEFT/RIGHT/FULL JOIN)
   off three `proc import ... DBMS=xlsx` reads from a SAS-Studio cloud
   folder. Each is substituted below with an inline DATALINES step
   carrying the same columns the SQL below reads: score_data (stu_id,
   gender, name), score_data_g (stu_id, gender, name -- no scores) and
   score_data_ng (stu_id, score1-3, name -- no gender), with a
   deliberately partial key overlap (stu_id 5 only in score_data_g,
   stu_id 6 only in score_data_ng) so the JOIN variants below produce
   different row counts, matching what the comments already say
   ("stu_id = 1l in not included" style checks). Every PROC SQL / PROC
   PRINT step is unmodified from the source. */

data score_data;
	length gender $1 name $10;
	input stu_id gender $ name $;
	datalines;
1 m Alice
2 f Brian
3 m Carla
4 f Deshawn
;
run;


proc sql;
	create table scoredata0 as
	select 	stu_id,
			gender,
			name
	from score_data
	where gender in ('m');
quit;


proc sql;
	select *
	from score_data;
quit;


proc sql;
	select	stu_id,
			gender,
			name
	from score_data
	where gender in ('m');
quit;


data score_data_ng;
	length name $10;
	input stu_id score1 score2 score3 name $;
	datalines;
1 90 85 78 Alice
2 72 91 88 Brian
3 95 91 97 Carla
4 60 65 70 Deshawn
6 88 90 92 Farid
;
run;


data score_data_g;
	length gender $1 name $10;
	input stu_id gender $ name $;
	datalines;
1 m Alice
2 f Brian
3 m Carla
4 f Deshawn
5 f Emeka
;
run;

proc sql;
	create table inner_sql as
	select 	g.stu_id,
			score1,
			score2,
			score3,
			gender,
			g.Name
	from score_data_g as g inner join score_data_ng as ng
	on g.stu_id = ng.stu_id;

quit;

proc sql;
	create table inner_sql_where as
	select 	g.stu_id,
			score1,
			score2,
			score3,
			gender,
			g.Name
	from score_data_g as g, score_data_ng as ng
	where g.stu_id = ng.stu_id;

quit;

proc print data=score_data_g;
title "students gender information - stu_id = 1l in not included";
run;


proc print data=score_data_ng;
title "students gender information - stu_id = 5 in not included";
run;

proc print data=inner_sql;
title "INNER JOIN + ON";
run;

proc print data=inner_sql_where;
title "WHERE JOIN";
run;


/*
Outher JOIN (LEFT, RIGHT, FULL)
*/

proc sql;
	select 	g.stu_id, ng.stu_id,
			score1,
			score2,
			score3,
			gender,
			g.Name
	from score_data_g as g left join score_data_ng as ng
	on g.stu_id = ng.stu_id;
quit;


proc sql;
	select 	g.stu_id, ng.stu_id,
			score1,
			score2,
			score3,
			gender,
			g.Name
	from score_data_g as g right join score_data_ng as ng
	on g.stu_id = ng.stu_id;
quit;

proc sql;
	select 	g.stu_id, ng.stu_id,
			score1,
			score2,
			score3,
			gender,
			g.Name
	from score_data_g as g full join score_data_ng as ng
	on g.stu_id = ng.stu_id;
quit;
