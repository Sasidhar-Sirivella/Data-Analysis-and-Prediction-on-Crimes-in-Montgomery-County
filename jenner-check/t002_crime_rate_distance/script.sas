/* Mock rows standing in for project.finaldata1 and Police Dist.xlsx */
data finaldata1;
  input incident_id zip_code population police_district_name :$12. latitude longitude;
  datalines;
1 20910 36000 Silver_Spring 38.9951 -77.0261
2 20910 36000 Silver_Spring 38.9990 -77.0300
3 20910 36000 Silver_Spring 39.0010 -77.0200
4 20901 31000 Silver_Spring 39.0200 -77.0000
5 20902 45000 Wheaton 39.0400 -77.0500
6 20902 45000 Wheaton 39.0350 -77.0450
7 20850 52000 Rockville 39.0840 -77.1500
;
run;

data import;
  input police_district_name :$12. latitude1 longitude1;
  datalines;
Silver_Spring 38.9917 -77.0290
Wheaton 39.0390 -77.0500
Rockville 39.0850 -77.1530
;
run;

/* Calculating Crime Rate */
proc sql;
create table crime_zipcode as
select count(incident_id) as count, zip_code, population
from finaldata1
group by zip_code,population;
quit;

data crime_rate;
set crime_zipcode;
crime_rate=(count/population)*100;
run;

proc sql;
create table finaldata1 as
select a.*,b.crime_rate
from finaldata1 a
left join crime_rate b
on a.zip_code=b.zip_code;
quit;

/* Calculating Distance between Police station and Crime Location */
proc sql;
create table file6 as
select a.*,b.latitude1,b.longitude1
from finaldata1 a
left join import b
on a.police_district_name=b.police_district_name;
quit;

data file7;
set file6;
distance_miles = geodist(latitude,longitude,latitude1,longitude1,'DM');
run;

proc means data=file7;
var distance_miles;
run;

proc print data=crime_rate; run;
