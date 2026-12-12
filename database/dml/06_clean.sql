-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 06: clean the data. Run as NAOMIE_ADMIN inside the PDB, after script 05.
-- The raw staging table STG_IMPORT_RAW is never changed. The cleaning is done on a copy,
-- STG_IMPORT_CLEAN, and every step writes the number of rows it changed into CLEANING_LOG.
-- Only the columns that are kept in the final design are copied (see docs/design/normalization.md).

SET ECHO ON
SET SERVEROUTPUT ON
SET LINESIZE 220
SET PAGESIZE 60

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE cleaning_log PURGE';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE stg_import_clean PURGE';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

CREATE TABLE cleaning_log (
  step_no           NUMBER(2)      CONSTRAINT nn_cleaning_log_step NOT NULL,
  step_description  VARCHAR2(200)  CONSTRAINT nn_cleaning_log_description NOT NULL,
  rows_changed      NUMBER(10)     CONSTRAINT nn_cleaning_log_rows NOT NULL,
  logged_at         DATE           DEFAULT SYSDATE CONSTRAINT nn_cleaning_log_logged_at NOT NULL
) TABLESPACE importcost_data;

-- Step 0: copy the columns that are kept (still text)
CREATE TABLE stg_import_clean TABLESPACE importcost_data AS
SELECT ref_period_id, ref_year, partner_code, partner_iso, partner_desc, classification_code, cmd_code, cmd_desc, cif_value, legacy_estimation_flag, is_net_wgt_estimated
FROM   stg_import_raw;

INSERT INTO cleaning_log (step_no, step_description, rows_changed)
SELECT 0, 'Copy the 11 kept columns from staging to STG_IMPORT_CLEAN', COUNT(*) FROM stg_import_clean;

-- Step 1: trim leading and trailing spaces in every text column
DECLARE
  v_rows NUMBER;
BEGIN
  UPDATE stg_import_clean
  SET    ref_period_id = TRIM(ref_period_id),
    ref_year = TRIM(ref_year),
    partner_code = TRIM(partner_code),
    partner_iso = TRIM(partner_iso),
    partner_desc = TRIM(partner_desc),
    classification_code = TRIM(classification_code),
    cmd_code = TRIM(cmd_code),
    cmd_desc = TRIM(cmd_desc),
    cif_value = TRIM(cif_value),
    legacy_estimation_flag = TRIM(legacy_estimation_flag),
    is_net_wgt_estimated = TRIM(is_net_wgt_estimated)
  WHERE  LNNVL(ref_period_id = TRIM(ref_period_id))
     OR LNNVL(ref_year = TRIM(ref_year))
     OR LNNVL(partner_code = TRIM(partner_code))
     OR LNNVL(partner_iso = TRIM(partner_iso))
     OR LNNVL(partner_desc = TRIM(partner_desc))
     OR LNNVL(classification_code = TRIM(classification_code))
     OR LNNVL(cmd_code = TRIM(cmd_code))
     OR LNNVL(cmd_desc = TRIM(cmd_desc))
     OR LNNVL(cif_value = TRIM(cif_value))
     OR LNNVL(legacy_estimation_flag = TRIM(legacy_estimation_flag))
     OR LNNVL(is_net_wgt_estimated = TRIM(is_net_wgt_estimated));
  v_rows := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_description, rows_changed)
  VALUES (1, 'Trim leading and trailing spaces in all text columns', v_rows);
  COMMIT;
END;
/

-- Step 2: HS chapter code must have two characters (1 becomes 01)
DECLARE
  v_rows NUMBER;
BEGIN
  UPDATE stg_import_clean SET cmd_code = LPAD(cmd_code, 2, '0') WHERE LENGTH(cmd_code) < 2;
  v_rows := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_description, rows_changed)
  VALUES (2, 'Pad the HS chapter code to 2 characters (leading zero restored)', v_rows);
  COMMIT;
END;
/

-- Step 3: convert text to DATE and NUMBER (the NLS parameter forces the dot as decimal separator)
ALTER TABLE stg_import_clean ADD (
  period_year         NUMBER(4),
  period_start_date   DATE,
  partner_code_n      NUMBER(5),
  cif_value_usd       NUMBER(18,3),
  estimation_flag     NUMBER(1),
  is_estimated        CHAR(1),
  is_aggregate        CHAR(1)
);

DECLARE
  v_rows NUMBER;
BEGIN
  UPDATE stg_import_clean
  SET    period_year       = TO_NUMBER(ref_year),
         period_start_date = TO_DATE(ref_period_id, 'YYYYMMDD'),
         partner_code_n    = TO_NUMBER(partner_code),
         cif_value_usd     = TO_NUMBER(cif_value, '999999999999999999D999999', 'NLS_NUMERIC_CHARACTERS=''.,'''),
         estimation_flag   = TO_NUMBER(legacy_estimation_flag),
         is_estimated      = CASE UPPER(is_net_wgt_estimated) WHEN 'TRUE' THEN 'Y' WHEN 'FALSE' THEN 'N' END;
  v_rows := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_description, rows_changed)
  VALUES (3, 'Convert year, period date, partner code, CIF value and flags to DATE/NUMBER/Y-N', v_rows);
  COMMIT;
END;
/

-- Step 4: merge spelling variants (one partner code must have one ISO code and one name)
DECLARE
  v_rows NUMBER;
BEGIN
  MERGE INTO stg_import_clean s
  USING (SELECT partner_code, partner_iso, partner_desc
         FROM  (SELECT partner_code, partner_iso, partner_desc,
                       ROW_NUMBER() OVER (PARTITION BY partner_code ORDER BY COUNT(*) DESC, partner_desc) AS rn
                FROM   stg_import_clean
                GROUP  BY partner_code, partner_iso, partner_desc)
         WHERE rn = 1) b
  ON (s.partner_code = b.partner_code)
  WHEN MATCHED THEN UPDATE SET s.partner_iso = b.partner_iso, s.partner_desc = b.partner_desc
    WHERE s.partner_iso <> b.partner_iso OR s.partner_desc <> b.partner_desc;
  v_rows := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_description, rows_changed)
  VALUES (4, 'Merge spelling variants of partner name and ISO code (most frequent form wins)', v_rows);
  COMMIT;
END;
/

-- Step 5: remove duplicate records (same year, partner and chapter)
DECLARE
  v_rows NUMBER;
BEGIN
  DELETE FROM stg_import_clean
  WHERE  ROWID IN (SELECT rid
                   FROM  (SELECT ROWID AS rid,
                                 ROW_NUMBER() OVER (PARTITION BY period_year, partner_code_n, cmd_code ORDER BY ROWID) AS rn
                          FROM   stg_import_clean)
                   WHERE rn > 1);
  v_rows := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_description, rows_changed)
  VALUES (5, 'Remove duplicate records (year, partner, chapter)', v_rows);
  COMMIT;
END;
/

-- Step 6: mark the world total (partner code 0) as an aggregate; all other partners are countries
UPDATE stg_import_clean SET is_aggregate = 'N';
DECLARE
  v_rows NUMBER;
BEGIN
  UPDATE stg_import_clean SET is_aggregate = 'Y' WHERE partner_code_n = 0;
  v_rows := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_description, rows_changed)
  VALUES (6, 'Flag the world total (partner code 0) as aggregate = Y', v_rows);
  COMMIT;
END;
/

-- Evidence: rows changed by each cleaning step
COLUMN step_description FORMAT A85
SELECT step_no, step_description, rows_changed FROM cleaning_log ORDER BY step_no;
SELECT COUNT(*) AS rows_after_cleaning FROM stg_import_clean;
SELECT COUNT(*) AS rows_with_failed_conversion FROM stg_import_clean
WHERE  period_year IS NULL OR period_start_date IS NULL OR partner_code_n IS NULL OR cif_value_usd IS NULL
   OR  estimation_flag IS NULL OR is_estimated IS NULL;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;
