       IDENTIFICATION DIVISION.
       PROGRAM-ID. READVSAM.
       AUTHOR. CLAUDE.
      *****************************************************************
      * PROGRAM TO READ VSAM KSDS FILE                                *
      *****************************************************************

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VSAM-FILE
               ASSIGN TO VSAMFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS VSAM-KEY
               FILE STATUS IS WS-FILE-STATUS.

       DATA DIVISION.
       FILE SECTION.
       FD  VSAM-FILE.
       01  VSAM-RECORD.
           05  VSAM-KEY                PIC X(10).
           05  VSAM-NAME               PIC X(30).
           05  VSAM-ADDRESS            PIC X(40).
           05  VSAM-CITY               PIC X(20).
           05  VSAM-STATE              PIC X(2).
           05  VSAM-ZIP                PIC X(10).
           05  FILLER                  PIC X(88).

       WORKING-STORAGE SECTION.
       01  WS-FILE-STATUS              PIC XX.
           88  WS-FILE-OK              VALUE '00'.
           88  WS-END-OF-FILE          VALUE '10'.

       01  WS-RECORD-COUNT             PIC 9(5) VALUE 0.
       01  WS-RECORD-COUNT-DISP        PIC Z,ZZ9.

       PROCEDURE DIVISION.
       0000-MAIN-LOGIC.
           PERFORM 1000-OPEN-FILE
           IF WS-FILE-OK
               PERFORM 2000-PROCESS-FILE
               PERFORM 3000-CLOSE-FILE
           END-IF
           PERFORM 9000-END-PROGRAM.

       1000-OPEN-FILE.
           OPEN INPUT VSAM-FILE
           IF NOT WS-FILE-OK
               DISPLAY 'ERROR OPENING VSAM FILE'
               DISPLAY 'FILE STATUS: ' WS-FILE-STATUS
           ELSE
               DISPLAY 'VSAM FILE OPENED SUCCESSFULLY'
           END-IF.

       2000-PROCESS-FILE.
           PERFORM 2100-READ-RECORD
           PERFORM 2200-PROCESS-RECORDS
               UNTIL WS-END-OF-FILE.

       2100-READ-RECORD.
           READ VSAM-FILE
               AT END
                   SET WS-END-OF-FILE TO TRUE
               NOT AT END
                   ADD 1 TO WS-RECORD-COUNT
                   PERFORM 2300-DISPLAY-RECORD
           END-READ.

       2200-PROCESS-RECORDS.
           PERFORM 2100-READ-RECORD.

       2300-DISPLAY-RECORD.
           DISPLAY '-------------------------------------------'
           DISPLAY 'RECORD #: ' WS-RECORD-COUNT
           DISPLAY 'KEY     : ' VSAM-KEY
           DISPLAY 'NAME    : ' VSAM-NAME
           DISPLAY 'ADDRESS : ' VSAM-ADDRESS
           DISPLAY 'CITY    : ' VSAM-CITY
           DISPLAY 'STATE   : ' VSAM-STATE
           DISPLAY 'ZIP     : ' VSAM-ZIP.

       3000-CLOSE-FILE.
           CLOSE VSAM-FILE
           IF WS-FILE-OK
               DISPLAY '-------------------------------------------'
               MOVE WS-RECORD-COUNT TO WS-RECORD-COUNT-DISP
               DISPLAY 'TOTAL RECORDS READ: ' WS-RECORD-COUNT-DISP
               DISPLAY 'VSAM FILE CLOSED SUCCESSFULLY'
           ELSE
               DISPLAY 'ERROR CLOSING VSAM FILE'
               DISPLAY 'FILE STATUS: ' WS-FILE-STATUS
           END-IF.

       9000-END-PROGRAM.
           STOP RUN.
