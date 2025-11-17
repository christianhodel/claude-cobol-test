//LOADDB2  JOB (ACCT),'LOAD DB2 TABLE',
//             CLASS=A,
//             MSGCLASS=X,
//             MSGLEVEL=(1,1),
//             NOTIFY=&SYSUID
//*****************************************************************
//* JCL TO CREATE DB2 TABLE AND LOAD DATA FROM FLAT FILE        *
//*****************************************************************
//*
//*****************************************************************
//* STEP 1: CREATE DB2 TABLE                                     *
//*****************************************************************
//CREATETB EXEC PGM=IKJEFT01,REGION=0M
//STEPLIB  DD DSN=DSN.V12R1.SDSNLOAD,DISP=SHR
//SYSTSPRT DD SYSOUT=*
//SYSPRINT DD SYSOUT=*
//SYSUDUMP DD SYSOUT=*
//SYSTSIN  DD *
  DSN SYSTEM(DB2P)
  RUN PROGRAM(DSNTEP2) PLAN(DSNTEP12) -
      LIB('DSN.V12R1.RUNLIB.LOAD')
  END
/*
//SYSIN    DD *
  -- Drop table if exists
  DROP TABLE CUSTOMER_TABLE;

  -- Create customer table
  CREATE TABLE CUSTOMER_TABLE
  (
      CUST_KEY      CHAR(10)     NOT NULL,
      CUST_NAME     CHAR(30)     NOT NULL WITH DEFAULT,
      CUST_ADDRESS  CHAR(40)     NOT NULL WITH DEFAULT,
      CUST_CITY     CHAR(20)     NOT NULL WITH DEFAULT,
      CUST_STATE    CHAR(2)      NOT NULL WITH DEFAULT,
      CUST_ZIP      CHAR(10)     NOT NULL WITH DEFAULT,
      PRIMARY KEY (CUST_KEY)
  )
  IN DATABASE YOUR_DATABASE
  IN YOUR_TABLESPACE;

  -- Grant permissions
  GRANT SELECT, INSERT, UPDATE, DELETE ON CUSTOMER_TABLE TO PUBLIC;

  -- Display confirmation
  SELECT COUNT(*) AS TABLE_COUNT
  FROM SYSIBM.SYSTABLES
  WHERE NAME = 'CUSTOMER_TABLE';
/*
//*
//*****************************************************************
//* STEP 2: LOAD DATA USING DB2 LOAD UTILITY                    *
//*****************************************************************
//LOADDATA EXEC PGM=DSNUTILB,REGION=0M,
//             COND=(4,LT,CREATETB)
//STEPLIB  DD DSN=DSN.V12R1.SDSNLOAD,DISP=SHR
//SYSPRINT DD SYSOUT=*
//SYSUDUMP DD SYSOUT=*
//SYSPUNCH DD SYSOUT=*
//SYSREC00 DD DSN=VSAMDATA,DISP=SHR
//SORTOUT  DD DSN=&&SORTOUT,
//            UNIT=SYSDA,
//            SPACE=(CYL,(5,5),RLSE)
//UTPRINT  DD SYSOUT=*
//SYSIN    DD *
  LOAD DATA
    INDDN SYSREC00
    INTO TABLE CUSTOMER_TABLE
    (
      CUST_KEY      POSITION(1:10)   CHAR(10),
      CUST_NAME     POSITION(11:40)  CHAR(30),
      CUST_ADDRESS  POSITION(41:80)  CHAR(40),
      CUST_CITY     POSITION(81:100) CHAR(20),
      CUST_STATE    POSITION(101:102) CHAR(2),
      CUST_ZIP      POSITION(103:112) CHAR(10)
    )
    RESUME YES
    REPLACE
    ENFORCE CONSTRAINTS
/*
//*
//*****************************************************************
//* STEP 3: VERIFY DATA LOADED                                   *
//*****************************************************************
//VERIFY   EXEC PGM=IKJEFT01,REGION=0M,
//             COND=((4,LT,CREATETB),(4,LT,LOADDATA))
//STEPLIB  DD DSN=DSN.V12R1.SDSNLOAD,DISP=SHR
//SYSTSPRT DD SYSOUT=*
//SYSPRINT DD SYSOUT=*
//SYSUDUMP DD SYSOUT=*
//SYSTSIN  DD *
  DSN SYSTEM(DB2P)
  RUN PROGRAM(DSNTEP2) PLAN(DSNTEP12) -
      LIB('DSN.V12R1.RUNLIB.LOAD')
  END
/*
//SYSIN    DD *
  -- Count total rows
  SELECT 'TOTAL ROWS LOADED:' AS MESSAGE,
         COUNT(*) AS ROW_COUNT
  FROM CUSTOMER_TABLE;

  -- Display first 5 rows
  SELECT CUST_KEY,
         CUST_NAME,
         CUST_CITY,
         CUST_STATE
  FROM CUSTOMER_TABLE
  ORDER BY CUST_KEY
  FETCH FIRST 5 ROWS ONLY;

  -- Display last 5 rows
  SELECT CUST_KEY,
         CUST_NAME,
         CUST_CITY,
         CUST_STATE
  FROM CUSTOMER_TABLE
  ORDER BY CUST_KEY DESC
  FETCH FIRST 5 ROWS ONLY;
/*
//*
