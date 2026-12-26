/*==================================================================
DCIR : number of GP consultations per doctor and month

Input  : ER_PRS_F (SNDS portal, Oracle)
Output : SASDATA1.DCIR_CONSULT_GP
         one row per doctor (PFS_EXE_NUM) x YEAR x MONTH, NB_CONSULT

How it works : ER_PRS_F is very large, so it is read one flux
(FLX_DIS_DTD, month of data arrival) at a time, then summed.
%connectora is the Oracle connection macro provided by the portal.
==================================================================*/

/*################ PARAMETERS : TO CHANGE HERE ################*/
%LET START   = 20210101;     /* first day of care */
%LET END     = 20210131;     /* last day of care (test : 1 month) */
%LET NB_FLUX = 0;            /* extra flux for late data (test : 0, full : 4) */
%LET SPE     = 1, 22, 23;    /* doctor specialty : GPs */
%LET ACTS    =               /* consultation codes (PRS_NAT_REF) */
  1109, 1110, 1111, 1112, 1113,                          /* main */
  1089, 1090, 1091, 1092, 1093, 1094, 1098, 1099, 1101,  /* other */
  1102, 1103, 1104, 1105, 1107, 1114, 1115, 1117, 1118,
  1122, 1123, 1140, 1168, 1434, 1929, 2414, 2426, 4316, 9421;
/*#############################################################*/

%macro extract_consult;
  %local I NB_MONTHS D_START D_END D_FLUX RC;
  proc datasets lib=work nolist nowarn;
    delete DCIR_TMP_:;
  quit;

  /* Dates written for Oracle : DATE 'yyyy-mm-dd' */
  data _null_;
    d1 = input("&START", yymmdd8.);
    d2 = input("&END", yymmdd8.);
    call symputx('D_START', cats("DATE'", put(d1, yymmdd10.), "'"));
    call symputx('D_END',   cats("DATE'", put(d2, yymmdd10.), "'"));
    call symputx('NB_MONTHS', intck('month', d1, d2) + 1 + &NB_FLUX);
  run;

  /* Step 1. One query per flux (care of month M arrives from M+1) */
  %do I = 1 %to &NB_MONTHS;
    data _null_;
      flux = intnx('month', input("&START", yymmdd8.), &I, 'beginning');
      call symputx('D_FLUX', cats("DATE'", put(flux, yymmdd10.), "'"));
    run;

    proc sql;
    %connectora;
      CREATE TABLE work.DCIR_TMP_F&I AS SELECT * FROM connection to oracle (
        SELECT PFS_EXE_NUM,
               SUBSTR(EXE_SOI_AMD, 1, 4) AS YEAR,
               SUBSTR(EXE_SOI_AMD, 5, 2) AS MONTH,
               /* +1 = act, -1 = cancellation, 0 = not valued */
               SUM(SIGN(NVL(PRS_ACT_QTE, 0))) AS NB_CONSULT
        FROM ER_PRS_F
        WHERE FLX_DIS_DTD = &D_FLUX
          AND EXE_SOI_DTD BETWEEN &D_START AND &D_END
          AND PSE_SPE_COD IN (&SPE)
          AND PRS_NAT_REF IN (&ACTS)
          AND CPL_MAJ_TOP <> 2                         /* no add-on rows */
          AND PFS_EXE_NUM <> '00000000'                /* known doctor */
          AND PSE_STJ_COD NOT IN (61, 62, 63, 64, 69)  /* no salaried doctors */
          AND (DPN_QLF <> 71                           /* no hospital activity */
               OR (DPN_QLF = 0 AND PRS_DPN_QLP <> 71))
        GROUP BY PFS_EXE_NUM, SUBSTR(EXE_SOI_AMD, 1, 4), SUBSTR(EXE_SOI_AMD, 5, 2)
      );
      %let RC = &SQLRC;
    disconnect from oracle;
    quit;

    /* Stop if a flux failed : the total would be incomplete */
    %if &RC > 4 %then %do;
      %put ERROR: flux &I failed, program stopped.;
      %abort cancel;
    %end;
  %end;

  /* Step 2. Sum over all flux */
  data work.DCIR_TMP_ALL;
    set work.DCIR_TMP_F:;
  run;
  proc sql;
    CREATE TABLE SASDATA1.DCIR_CONSULT_GP AS
    SELECT PFS_EXE_NUM, YEAR, MONTH, SUM(NB_CONSULT) AS NB_CONSULT
    FROM work.DCIR_TMP_ALL
    GROUP BY PFS_EXE_NUM, YEAR, MONTH;
  quit;

  proc datasets lib=work nolist nowarn;
    delete DCIR_TMP_:;
  quit;
%mend;

%extract_consult;
