/* Mock rows standing in for project.finaldata1 (crime.csv is not in the repo) */
data finaldata1;
  infile datalines dlm='|';
  informat start_date_time dispatch_date___time datetime20.;
  length crime_name1 $24;
  input incident_id zip_code crime_name1 start_date_time dispatch_date___time;
  format start_date_time dispatch_date___time datetime20.;
  datalines;
1|20910|Crime Against Person|05JAN2017:02:15:00|05JAN2017:02:40:00
2|20910|Crime Against Property|05JAN2017:07:30:00|05JAN2017:07:41:00
3|20901|Crime Against Property|06JAN2017:13:05:00|06JAN2017:13:50:00
4|20901|Crime Against Society|06JAN2017:19:45:00|06JAN2017:19:52:00
5|20902|Other|07JAN2017:23:59:00|08JAN2017:00:10:00
6|20902|Crime Against Person|08JAN2017:11:00:00|08JAN2017:10:50:00
7|20910|Crime Against Property|09JAN2017:16:20:00|09JAN2017:16:35:00
8|20910|Crime Against Property|10JAN2017:03:00:00|12JAN2017:09:00:00
;
run;

/* Deriving start & dispatch date and time */
data file3;
set finaldata1;
format start_date dispatch_date date9.;
format start_time dispatch_time time.;
start_date = datepart(start_date_time);
dispatch_date = datepart(dispatch_date___time);
start_time = timepart(start_date_time);
dispatch_time = timepart(dispatch_date___time);
run;

/* Defining Timeshift based on Start Time */
data file4;
set file3;
format timeshift $10.;
   select;
      when ("00:00:00"t <= start_time < "06:00:00"t) timeshift="12am-6am";
      when ("06:00:00"t <= start_time< "12:00:00"t) timeshift="6am-12pm";
      when ("12:00:00"t <= start_time< "18:00:00"t) timeshift="12pm-6pm";
      when ("18:00:00"t <= start_time< "24:00:00"t) timeshift="6pm-12am";
      otherwise timeshift="";  * representing "unknown" day ;
   end;
run;

/* Calculating Response Time in minutes */
data file5;
set file4;
Response_time_min = (dispatch_date___time-start_date_time)/60;
run;

data file7;
set file5;
if response_time_min < 0 then response_time1=.;
else if response_time_min > 2880 then response_time1=.;
else response_time1 = response_time_min;
run;

proc sql;
create table response_time as
select mean(response_time1) as mean_res_time, timeshift
from file7
group by timeshift;
quit;

proc sql;
create table time_shift as
select count(incident_id) as count,crime_name1,timeshift
from file7
group by crime_name1,timeshift;
quit;

proc print data=file7; var incident_id start_time timeshift response_time_min response_time1; run;
proc print data=response_time; run;
proc print data=time_shift; run;
