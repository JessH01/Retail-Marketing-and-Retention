DATA RAWSALES;
	INFILE DATALINES;
	INPUT Customer_id :$8. ZIP_CODE PROMOS FRE CLUSTYPE MON PBLOUSES PJACKETS;
	DATALINES;
C0001 30301 13 6 1 182.14 0.02 0.25
C0002 60601 6 13 4 249.80 0.36 0.06
C0003 94101 5 15 16 190.54 0.10 0.17
C0004 73301 4 5 8 381.08 0.25 0.17
C0005 2108 4 14 15 57.85 0.09 0.17
C0006 10001 7 11 18 190.89 0.22 0.17
C0007 30301 20 7 23 77.10 0.23 0.06
C0008 60601 6 4 11 243.17 0.25 0.15
C0009 94101 20 15 5 319.80 0.19 0.28
C0010 73301 14 11 2 129.43 0.07 0.23
C0011 2108 5 11 7 229.07 0.35 0.22
C0012 10001 12 4 10 82.50 0.17 0.23
C0013 30301 7 17 1 191.81 0.38 0.02
C0014 60601 20 12 4 162.44 0.14 0.15
C0015 94101 17 4 16 342.39 0.38 0.14
C0016 73301 5 3 8 303.22 0.12 0.17
C0017 2108 17 11 15 297.99 0.35 0.10
C0018 10001 17 13 18 100.50 0.05 0.02
C0019 30301 12 6 23 305.81 0.16 0.28
C0020 60601 18 4 11 99.89 0.16 0.08
C0021 94101 7 15 5 351.03 0.11 0.12
C0022 73301 14 14 2 384.78 0.06 0.05
C0023 2108 10 9 7 44.34 0.33 0.05
C0024 10001 12 2 10 92.44 0.21 0.18
;
RUN;

DATA ZIPCODE_F;
	INPUT ZIP_CODE Region :$10.;
	DATALINES;
2108 Northeast
10001 Northeast
30301 South
60601 Midwest
73301 South
94101 West
;
RUN;

PROC MEANS Data=RAWSALES;
RUN;

Data NEWSALES;
set RAWSALES;
if PROMOS>11 then promo_responder="FREQ";
else promo_responder="NOT";
run;

Data NEWSALES;
set newsales;
if FRE>10 then freq_class="FREQ";
else freq_class="NOT";
run;

Data NEWSALES;
length cluster_det $ 25;
set newsales;
if CLUSTYPE=10 THEN cluster_det="Home Sweet Home";
else if CLUSTYPE=1 THEN cluster_det='Upper Crust';
else if CLUSTYPE=4 THEN cluster_det='Mid-Life Success';
else if CLUSTYPE=16 THEN cluster_det='Country Home Family';
else if CLUSTYPE=8 THEN cluster_det='Movers and Shakers';
else if CLUSTYPE=15 THEN cluster_det='Great Beginnings';
else if CLUSTYPE=18 THEN cluster_det='White Picket Fence';
else if CLUSTYPE=23 THEN cluster_det='Settled In';
else if CLUSTYPE=11 THEN cluster_det='Family Ties';
else if CLUSTYPE=5 THEN cluster_det='Prosperous Metro Mix';
else cluster_det="Other Type";
run;

PROC SORT Data=NEWSALES;
BY ZIP_CODE;
RUN;

DATA NEWSALES2;
MERGE NEWSALES ZIPCODE_F;
by ZIP_CODE;
PROC SORT Data=newsales2;
BY Customer_id;
RUN;

DATA SALES_FINAL;
SET NEWSALES2;
IF Customer_id="" then delete;
RUN;

PROC FREQ Data=SALES_FINAL;
TABLES promo_responder*cluster_det/ chisq;
RUN;

PROC FREQ Data=SALES_FINAL;
TABLES promo_responder*Region/ chisq;
RUN;

PROC REG Data=sales_final;
MODEL PROMOS = FRE;
RUN;

PROC SGPLOT Data=sales_final;
title 'Linear Regression Plot Fit';
reg y= PROMOS x= FRE / cli clm;
RUN;

DATA SALES_FINAL;
SET SALES_FINAL;
amt_blouse= MON*PBLOUSES;
amt_jacket= MON*PJACKETS;
RUN;

PROC REG Data=sales_final;
MODEL FRE = amt_jacket;
RUN;

PROC SGPLOT Data=sales_final;
title 'Linear Regression Plot Fit';
reg y= FRE x= amt_jacket / cli clm;
RUN;

PROC REG Data=sales_final;
MODEL FRE = amt_blouse;
RUN;

PROC SGPLOT Data=sales_final;
title 'Linear Regression Plot Fit';
reg y= FRE x= amt_blouse / cli clm;
RUN;
