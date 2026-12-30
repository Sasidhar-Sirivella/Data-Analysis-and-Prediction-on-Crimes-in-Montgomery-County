/* Mock rows standing in for project.file7 */
data file7;
  input incident_id start_date :date9. crime_rate;
  format start_date date9.;
  datalines;
1 15JUL2016 0.40
2 20OCT2016 0.42
3 05DEC2016 0.45
4 12FEB2017 0.47
5 10APR2017 0.50
6 18JUL2017 0.52
7 02NOV2017 0.55
8 09JAN2018 0.54
9 22MAY2018 0.58
10 30AUG2018 0.60
11 14OCT2018 0.61
12 03MAR2019 0.63
;
run;

/* Creating Season variable */
data file7;
set file7;
FORMAT date_new yymmn6.;
date_new = start_date;
Format season $10.;
if month(start_date) in (12,1,2) then season = "Winter";
else if month(start_date) in (3,4,5) then season = "Spring";
else if month(start_date) in (6,7,8) then season = "Summer";
else if month(start_date) in (9,10,11) then season = "Fall";
Format start_month start_year 8.;
start_month = month(start_date);
start_year = year(start_date);
run;

data file7;
set file7;
Format quarter $20.;
if month(start_date) in (6,7,8) and year(start_date)=2016 then quarter = "16.3Summer";
else if month(start_date) in (9,10,11) and year(start_date)=2016 then quarter = "16.4Fall";
else if month(start_date)=12 and year(start_date)=2016 then quarter = "17.1Winter";
else if month(start_date) in (1,2) and year(start_date)=2017 then quarter = "17.1Winter";
else if month(start_date) in (3,4,5) and year(start_date)=2017 then quarter = "17.2Spring";
else if month(start_date) in (6,7,8) and year(start_date)=2017 then quarter = "17.3Summer";
else if month(start_date) in (9,10,11) and year(start_date)=2017 then quarter = "17.4Fall";
else if month(start_date)=12 and year(start_date)=2017 then quarter = "18.1Winter";
else if month(start_date) in (1,2) and year(start_date)=2018 then quarter = "18.1Winter";
else if month(start_date) in (3,4,5) and year(start_date)=2018 then quarter = "18.2Spring";
else if month(start_date) in (6,7,8) and year(start_date)=2018 then quarter = "18.3Summer";
else if month(start_date) in (9,10,11) and year(start_date)=2018 then quarter = "18.4Fall18";
else if month(start_date)=12 and year(start_date)=2018 then quarter = "19.1Winter";
else if month(start_date) in (1,2) and year(start_date)=2019 then quarter = "19.1Winter";
else if month(start_date) in (3,4,5) and year(start_date)=2019 then quarter = "19.2Spring";
run;

/* GLM regression for Avg Crime Rate */
proc sql;
create table test1 as
select mean(crime_rate) as Avg_crime_rate,quarter
from file7
group by quarter;
quit;

data test1;
set test1(drop=quarter);
Tslot=_N_;
run;

proc reg data=test1 outest=RegOut;
   OxyHat: model Avg_crime_rate = Tslot;
   title 'Regression Scoring Example';
run;
proc print data=RegOut;
   title2 'OUTEST= Data Set from PROC REG';
run;
proc score data=test1 score=RegOut out=RScoreP type=parms;
   var Tslot;
run;
proc print data=RScoreP;
   title2 'Predicted Scores for Regression';
run;
proc score data=test1 score=RegOut out=RScoreR type=parms;
   var Avg_crime_rate Tslot;
run;
proc print data=RScoreR;
   title2 'Negative Residual Scores for Regression';
run;
