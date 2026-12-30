/* Mock rows standing in for project.file7 */
data file7;
  infile datalines dlm='|';
  length place $32 crime_name1 $24;
  input incident_id place crime_name1;
  datalines;
1|Retail - Department/Discount|Crime Against Property
2|Retail - Other|Crime Against Property
3|Parking Lot - Residential|Crime Against Property
4|Parking Lot - Commercial|Crime Against Society
5|Residence - Single Family|Crime Against Person
6|Residence - Apartment|Crime Against Person
7|Residence - Single Family|Crime Against Property
8|Street - In vehicle|Crime Against Society
9|Street - Residential|Other
10|School/College|Crime Against Person
;
run;

data file7;
set file7;
format place1 $20.;
if substr(place,1,6) = "Retail" then place1="Retail";
else if substr(place,1,7) = "Parking" then place1="Parking Lot";
else if substr(place,1,9) = "Residence" then place1="Residence";
else if substr(place,1,6) = "Street" then place1="Street";
else place1="Others";
run;

proc sql;
create table place as
select count(incident_id) as count, place1
from file7
group by place1;
quit;

proc sql;
create table place1 as
select count(incident_id) as count, place1,crime_name1
from file7
group by place1,crime_name1;
quit;

proc print data=place; run;
proc print data=place1; run;
