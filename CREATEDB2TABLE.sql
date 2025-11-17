-- *****************************************************************
-- * DDL TO CREATE CUSTOMER TABLE IN DB2                          *
-- *****************************************************************

-- Drop table if it exists
DROP TABLE CUSTOMER_TABLE;

-- Create the customer table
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

-- Create an index on the primary key
CREATE UNIQUE INDEX CUST_KEY_IDX
    ON CUSTOMER_TABLE (CUST_KEY)
    USING STOGROUP YOUR_STOGROUP
    PRIQTY 720
    SECQTY 72
    ERASE NO
    CLOSE NO;

-- Grant permissions (adjust as needed)
GRANT SELECT, INSERT, UPDATE, DELETE ON CUSTOMER_TABLE TO PUBLIC;

-- Display table information
SELECT * FROM SYSIBM.SYSTABLES
WHERE NAME = 'CUSTOMER_TABLE';

SELECT * FROM SYSIBM.SYSCOLUMNS
WHERE TBNAME = 'CUSTOMER_TABLE'
ORDER BY COLNO;
