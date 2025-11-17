//READDB2  JOB (ACCT),'READ DB2 TABLE',
//             CLASS=A,
//             MSGCLASS=X,
//             MSGLEVEL=(1,1),
//             NOTIFY=&SYSUID
//*****************************************************************
//* JCL TO PRECOMPILE, COMPILE, BIND, AND RUN DB2 COBOL PROGRAM *
//*****************************************************************
//*
//*****************************************************************
//* STEP 1: DB2 PRECOMPILE                                       *
//*****************************************************************
//PCDB2    EXEC PGM=DSNHPC,
//             PARM='HOST(COB2),APOSTSQL'
//STEPLIB  DD DSN=DSN.V12R1.SDSNLOAD,DISP=SHR
//SYSLIB   DD DSN=YOUR.COPY.LIB,DISP=SHR
//SYSTERM  DD SYSOUT=*
//SYSPRINT DD SYSOUT=*
//SYSUDUMP DD SYSOUT=*
//SYSIN    DD DSN=YOUR.SOURCE.LIB(READDB2),DISP=SHR
//SYSCIN   DD DSN=&&DBRM,DISP=(MOD,PASS),
//            UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSPUNCH DD DSN=&&PCCOBOL,DISP=(MOD,PASS),
//            UNIT=SYSDA,SPACE=(CYL,(1,1))
//*
//*****************************************************************
//* STEP 2: COMPILE COBOL PROGRAM                                *
//*****************************************************************
//COMPILE  EXEC PGM=IGYCRCTL,REGION=0M,
//             COND=(4,LT,PCDB2)
//STEPLIB  DD DSN=IGY.V6R3M0.SIGYCOMP,DISP=SHR
//SYSPRINT DD SYSOUT=*
//SYSLIN   DD DSN=&&LOADSET,DISP=(MOD,PASS),
//            UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT1   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT2   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT3   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT4   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT5   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT6   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT7   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSIN    DD DSN=&&PCCOBOL,DISP=(OLD,DELETE)
//*
//*****************************************************************
//* STEP 3: LINK EDIT WITH DB2 LIBRARIES                         *
//*****************************************************************
//LKED     EXEC PGM=IEWL,REGION=0M,
//             COND=((4,LT,PCDB2),(4,LT,COMPILE))
//SYSPRINT DD SYSOUT=*
//SYSLIB   DD DSN=CEE.SCEELKED,DISP=SHR
//         DD DSN=DSN.V12R1.SDSNLOAD,DISP=SHR
//SYSLIN   DD DSN=&&LOADSET,DISP=(OLD,DELETE)
//         DD DDNAME=SYSIN
//SYSLMOD  DD DSN=YOUR.LOAD.LIB(READDB2),DISP=SHR
//SYSUT1   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSIN    DD *
  INCLUDE SYSLIB(DSNHLI)
  ENTRY READDB2
  NAME READDB2(R)
/*
//*
//*****************************************************************
//* STEP 4: BIND PLAN                                            *
//*****************************************************************
//BIND     EXEC PGM=IKJEFT01,REGION=0M,
//             COND=((4,LT,PCDB2),(4,LT,COMPILE),(4,LT,LKED))
//STEPLIB  DD DSN=DSN.V12R1.SDSNLOAD,DISP=SHR
//SYSTSPRT DD SYSOUT=*
//SYSPRINT DD SYSOUT=*
//SYSUDUMP DD SYSOUT=*
//SYSTSIN  DD *
  DSN SYSTEM(DB2P)
  BIND PLAN(READDB2) -
       MEMBER(READDB2) -
       ACTION(REPLACE) -
       RETAIN -
       ISOLATION(CS) -
       VALIDATE(BIND) -
       RELEASE(COMMIT) -
       EXPLAIN(NO)
  END
/*
//DBRMLIB  DD DSN=&&DBRM,DISP=(OLD,DELETE)
//*
//*****************************************************************
//* STEP 5: EXECUTE PROGRAM                                      *
//*****************************************************************
//RUN      EXEC PGM=IKJEFT01,REGION=0M,
//             COND=((4,LT,PCDB2),(4,LT,COMPILE),
//             (4,LT,LKED),(4,LT,BIND))
//STEPLIB  DD DSN=YOUR.LOAD.LIB,DISP=SHR
//         DD DSN=DSN.V12R1.SDSNLOAD,DISP=SHR
//         DD DSN=CEE.SCEERUN,DISP=SHR
//SYSTSPRT DD SYSOUT=*
//SYSPRINT DD SYSOUT=*
//SYSOUT   DD SYSOUT=*
//SYSUDUMP DD SYSOUT=*
//SYSTSIN  DD *
  DSN SYSTEM(DB2P)
  RUN PROGRAM(READDB2) PLAN(READDB2)
  END
/*
//*
