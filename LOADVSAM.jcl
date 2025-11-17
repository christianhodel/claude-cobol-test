//LOADVSAM JOB (ACCT),'LOAD VSAM FILE',
//             CLASS=A,
//             MSGCLASS=X,
//             MSGLEVEL=(1,1),
//             NOTIFY=&SYSUID
//*****************************************************************
//* JCL TO CREATE AND LOAD VSAM KSDS FROM FLAT FILE             *
//*****************************************************************
//*
//*****************************************************************
//* STEP 1: DELETE AND DEFINE VSAM CLUSTER                       *
//*****************************************************************
//DEFVSAM  EXEC PGM=IDCAMS
//SYSPRINT DD SYSOUT=*
//SYSIN    DD *
  DELETE YOUR.VSAM.KSDS.FILE -
    CLUSTER -
    PURGE
  SET MAXCC=0

  DEFINE CLUSTER -
    (NAME(YOUR.VSAM.KSDS.FILE) -
    KEYS(10 0) -
    RECORDSIZE(200 200) -
    INDEXED -
    CYLINDERS(5 1) -
    FREESPACE(10 10) -
    SHAREOPTIONS(2 3) -
    REUSE) -
  DATA -
    (NAME(YOUR.VSAM.KSDS.FILE.DATA) -
    CONTROLINTERVALSIZE(4096)) -
  INDEX -
    (NAME(YOUR.VSAM.KSDS.FILE.INDEX))

  IF LASTCC = 0 THEN -
    LISTCAT ENTRIES(YOUR.VSAM.KSDS.FILE) ALL
/*
//*
//*****************************************************************
//* STEP 2: LOAD DATA FROM FLAT FILE TO VSAM                     *
//*****************************************************************
//REPRO    EXEC PGM=IDCAMS,COND=(0,LT,DEFVSAM)
//SYSPRINT DD SYSOUT=*
//INFILE   DD DSN=YOUR.INPUT.FLAT.FILE,DISP=SHR
//OUTFILE  DD DSN=YOUR.VSAM.KSDS.FILE,DISP=SHR
//SYSIN    DD *
  REPRO -
    INFILE(INFILE) -
    OUTFILE(OUTFILE) -
    REPLACE

  IF LASTCC = 0 THEN -
    LISTCAT ENTRIES(YOUR.VSAM.KSDS.FILE) ALL
/*
//*
