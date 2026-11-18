-- Cleanup 
DROP TABLE compression_test PURGE;

-- Cretae Table 
CREATE TABLE compression_test
(
    employee_id NUMBER,
    department_id NUMBER,
    department_name VARCHAR2(50),
    location VARCHAR2(50),
    status VARCHAR2(20),
    salary NUMBER
);

-- Insert records - 2 M 
INSERT INTO compression_test
SELECT
    LEVEL,
    MOD(LEVEL, 20),
    'DEPARTMENT_' || MOD(LEVEL, 20),
    'LOCATION_' || MOD(LEVEL, 10),
    CASE MOD(LEVEL, 3)
        WHEN 0 THEN 'ACTIVE'
        WHEN 1 THEN 'INACTIVE'
        ELSE 'PENDING'
    END,
    MOD(LEVEL, 50) * 1000
FROM dual
CONNECT BY LEVEL <= 2000000;

COMMIT;

-- Check Size 
SELECT
    segment_name,
    ROUND(bytes / 1024 / 1024, 2) AS size_mb
FROM user_segments
WHERE segment_name = 'COMPRESSION_TEST';

-- Check for compression 
select OWNER, TABLE_NAME, COMPRESSION, COMPRESS_FOR 
from dba_tables
where table_name = 'COMPRESSION_TEST';

-- For go forward basis 
ALTER TABLE compression_test ROW STORE COMPRESS ADVANCED;

-- compress existing data 
ALTER TABLE compression_test MOVE ROW STORE COMPRESS ADVANCED;
