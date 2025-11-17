       IDENTIFICATION DIVISION.
       PROGRAM-ID. READDB2.
       AUTHOR. CLAUDE.
      *****************************************************************
      * PROGRAM TO READ DB2 TABLE                                     *
      *****************************************************************

       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. IBM-370.
       OBJECT-COMPUTER. IBM-370.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *****************************************************************
      * SQL COMMUNICATION AREA                                        *
      *****************************************************************
           EXEC SQL
               INCLUDE SQLCA
           END-EXEC.

      *****************************************************************
      * DB2 TABLE DEFINITION                                          *
      *****************************************************************
           EXEC SQL
               DECLARE CUSTOMER_TABLE TABLE
               (CUST_KEY       CHAR(10) NOT NULL,
                CUST_NAME      CHAR(30),
                CUST_ADDRESS   CHAR(40),
                CUST_CITY      CHAR(20),
                CUST_STATE     CHAR(2),
                CUST_ZIP       CHAR(10))
           END-EXEC.

      *****************************************************************
      * CURSOR DECLARATION                                            *
      *****************************************************************
           EXEC SQL
               DECLARE CUST_CURSOR CURSOR FOR
               SELECT CUST_KEY,
                      CUST_NAME,
                      CUST_ADDRESS,
                      CUST_CITY,
                      CUST_STATE,
                      CUST_ZIP
               FROM CUSTOMER_TABLE
               ORDER BY CUST_KEY
           END-EXEC.

      *****************************************************************
      * HOST VARIABLES                                                *
      *****************************************************************
       01  HOST-VARIABLES.
           05  HV-CUST-KEY             PIC X(10).
           05  HV-CUST-NAME            PIC X(30).
           05  HV-CUST-ADDRESS         PIC X(40).
           05  HV-CUST-CITY            PIC X(20).
           05  HV-CUST-STATE           PIC X(2).
           05  HV-CUST-ZIP             PIC X(10).

      *****************************************************************
      * WORKING STORAGE VARIABLES                                     *
      *****************************************************************
       01  WS-RECORD-COUNT             PIC 9(5) VALUE 0.
       01  WS-RECORD-COUNT-DISP        PIC Z,ZZ9.
       01  WS-SQLCODE-DISP             PIC ----9.

       PROCEDURE DIVISION.
       0000-MAIN-LOGIC.
           PERFORM 1000-OPEN-CURSOR
           IF SQLCODE = 0
               PERFORM 2000-PROCESS-ROWS
               PERFORM 3000-CLOSE-CURSOR
           END-IF
           PERFORM 9000-END-PROGRAM.

       1000-OPEN-CURSOR.
           EXEC SQL
               OPEN CUST_CURSOR
           END-EXEC

           IF SQLCODE = 0
               DISPLAY 'CURSOR OPENED SUCCESSFULLY'
           ELSE
               DISPLAY 'ERROR OPENING CURSOR'
               MOVE SQLCODE TO WS-SQLCODE-DISP
               DISPLAY 'SQLCODE: ' WS-SQLCODE-DISP
           END-IF.

       2000-PROCESS-ROWS.
           PERFORM 2100-FETCH-ROW
           PERFORM 2200-PROCESS-NEXT
               UNTIL SQLCODE NOT = 0.

       2100-FETCH-ROW.
           EXEC SQL
               FETCH CUST_CURSOR
               INTO :HV-CUST-KEY,
                    :HV-CUST-NAME,
                    :HV-CUST-ADDRESS,
                    :HV-CUST-CITY,
                    :HV-CUST-STATE,
                    :HV-CUST-ZIP
           END-EXEC

           IF SQLCODE = 0
               ADD 1 TO WS-RECORD-COUNT
               PERFORM 2300-DISPLAY-ROW
           ELSE
               IF SQLCODE = 100
                   DISPLAY 'END OF DATA REACHED'
               ELSE
                   DISPLAY 'ERROR FETCHING ROW'
                   MOVE SQLCODE TO WS-SQLCODE-DISP
                   DISPLAY 'SQLCODE: ' WS-SQLCODE-DISP
               END-IF
           END-IF.

       2200-PROCESS-NEXT.
           PERFORM 2100-FETCH-ROW.

       2300-DISPLAY-ROW.
           DISPLAY '-------------------------------------------'
           DISPLAY 'RECORD #: ' WS-RECORD-COUNT
           DISPLAY 'KEY     : ' HV-CUST-KEY
           DISPLAY 'NAME    : ' HV-CUST-NAME
           DISPLAY 'ADDRESS : ' HV-CUST-ADDRESS
           DISPLAY 'CITY    : ' HV-CUST-CITY
           DISPLAY 'STATE   : ' HV-CUST-STATE
           DISPLAY 'ZIP     : ' HV-CUST-ZIP.

       3000-CLOSE-CURSOR.
           EXEC SQL
               CLOSE CUST_CURSOR
           END-EXEC

           IF SQLCODE = 0
               DISPLAY '-------------------------------------------'
               MOVE WS-RECORD-COUNT TO WS-RECORD-COUNT-DISP
               DISPLAY 'TOTAL RECORDS READ: ' WS-RECORD-COUNT-DISP
               DISPLAY 'CURSOR CLOSED SUCCESSFULLY'
           ELSE
               DISPLAY 'ERROR CLOSING CURSOR'
               MOVE SQLCODE TO WS-SQLCODE-DISP
               DISPLAY 'SQLCODE: ' WS-SQLCODE-DISP
           END-IF.

       9000-END-PROGRAM.
           STOP RUN.
