//READVSAM JOB (ACCT),'READ VSAM FILE',
//             CLASS=A,
//             MSGCLASS=X,
//             MSGLEVEL=(1,1),
//             NOTIFY=&SYSUID
//*****************************************************************
//* JCL TO COMPILE, LINK, AND RUN READVSAM COBOL PROGRAM         *
//*****************************************************************
//*
//*****************************************************************
//* STEP 1: COMPILE COBOL PROGRAM                                *
//*****************************************************************
//COMPILE  EXEC PGM=IGYCRCTL,REGION=0M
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
//SYSIN    DD DSN=YOUR.SOURCE.LIB(READVSAM),DISP=SHR
//*
//*****************************************************************
//* STEP 2: LINK EDIT                                            *
//*****************************************************************
//LKED     EXEC PGM=IEWL,REGION=0M,
//             COND=(0,LT,COMPILE)
//SYSPRINT DD SYSOUT=*
//SYSLIB   DD DSN=CEE.SCEELKED,DISP=SHR
//SYSLIN   DD DSN=&&LOADSET,DISP=(OLD,DELETE)
//         DD DDNAME=SYSIN
//SYSLMOD  DD DSN=YOUR.LOAD.LIB(READVSAM),DISP=SHR
//SYSUT1   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSIN    DD DUMMY
//*
//*****************************************************************
//* STEP 3: EXECUTE PROGRAM                                      *
//*****************************************************************
//GO       EXEC PGM=READVSAM,REGION=0M,
//             COND=((0,LT,COMPILE),(0,LT,LKED))
//STEPLIB  DD DSN=YOUR.LOAD.LIB,DISP=SHR
//         DD DSN=CEE.SCEERUN,DISP=SHR
//SYSOUT   DD SYSOUT=*
//SYSPRINT DD SYSOUT=*
//SYSUDUMP DD SYSOUT=*
//VSAMFILE DD DSN=YOUR.VSAM.KSDS.FILE,DISP=SHR
//*
