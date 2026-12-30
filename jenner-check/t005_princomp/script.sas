/* Mock rows standing in for the zip-level modelling table (final_SAS_data.csv) */
data model;
  input Avg_distance Avg_Response_time Unemployment_rate Race_Percentage Population count_beats;
  datalines;
1.2 14.5 3.1 55.0 36000 4
0.8 11.0 2.9 60.2 31000 3
2.4 22.3 5.2 48.7 45000 6
1.9 18.8 4.4 52.1 52000 5
0.6 9.7 2.5 63.0 28000 2
3.1 25.4 6.0 44.3 47000 7
1.5 15.9 3.8 57.4 39000 4
2.0 19.2 4.9 50.5 43000 5
0.9 12.1 3.0 61.8 30000 3
2.7 23.0 5.6 46.2 49000 6
;
run;

ods noproctitle;
ods graphics / imagemap=on;

proc princomp data=model plots(only)=(scree);
    var Avg_distance Avg_Response_time Unemployment_rate Race_Percentage Population count_beats;
run;
