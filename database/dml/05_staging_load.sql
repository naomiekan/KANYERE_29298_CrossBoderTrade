-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 05: load the raw CSV into a text-only staging table through an EXTERNAL TABLE.
-- Run as NAOMIE_ADMIN inside the PDB (SQL*Plus).
-- Before running: create the folder C:\importcost_data and copy the raw CSV into it
-- (file name: UNComtrade-trade-statistics-official-CAHS-20261206-1852.csv).
-- If you use another folder, change the path in the CREATE DIRECTORY line only.
-- All staging columns are VARCHAR2 so that no row is rejected during the load.

SET DEFINE OFF
SET SQLBLANKLINES ON
SET LINESIZE 220
SET PAGESIZE 60

CREATE OR REPLACE DIRECTORY dir_importcost_raw AS 'C:\importcost_data';

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE ext_import_raw';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

CREATE TABLE ext_import_raw (
  type_code                    VARCHAR2(100),
  freq_code                    VARCHAR2(100),
  ref_period_id                VARCHAR2(100),
  ref_year                     VARCHAR2(100),
  ref_month                    VARCHAR2(100),
  period_txt                   VARCHAR2(100),
  reporter_code                VARCHAR2(100),
  reporter_iso                 VARCHAR2(100),
  reporter_desc                VARCHAR2(100),
  flow_code                    VARCHAR2(100),
  flow_desc                    VARCHAR2(100),
  partner_code                 VARCHAR2(100),
  partner_iso                  VARCHAR2(100),
  partner_desc                 VARCHAR2(100),
  partner2_code                VARCHAR2(100),
  partner2_iso                 VARCHAR2(100),
  partner2_desc                VARCHAR2(100),
  classification_code          VARCHAR2(100),
  classification_search_code   VARCHAR2(100),
  is_original_classification   VARCHAR2(100),
  cmd_code                     VARCHAR2(100),
  cmd_desc                     VARCHAR2(1000),
  aggr_level                   VARCHAR2(100),
  is_leaf                      VARCHAR2(100),
  customs_code                 VARCHAR2(100),
  customs_desc                 VARCHAR2(100),
  mos_code                     VARCHAR2(100),
  mot_code                     VARCHAR2(100),
  mot_desc                     VARCHAR2(100),
  qty_unit_code                VARCHAR2(100),
  qty_unit_abbr                VARCHAR2(100),
  qty                          VARCHAR2(100),
  is_qty_estimated             VARCHAR2(100),
  alt_qty_unit_code            VARCHAR2(100),
  alt_qty_unit_abbr            VARCHAR2(100),
  alt_qty                      VARCHAR2(100),
  is_alt_qty_estimated         VARCHAR2(100),
  net_wgt                      VARCHAR2(100),
  is_net_wgt_estimated         VARCHAR2(100),
  gross_wgt                    VARCHAR2(100),
  is_gross_wgt_estimated       VARCHAR2(100),
  cif_value                    VARCHAR2(100),
  fob_value                    VARCHAR2(100),
  primary_value                VARCHAR2(100),
  legacy_estimation_flag       VARCHAR2(100),
  is_reported                  VARCHAR2(100),
  is_aggregate_src             VARCHAR2(100)
)
ORGANIZATION EXTERNAL (
  TYPE ORACLE_LOADER
  DEFAULT DIRECTORY dir_importcost_raw
  ACCESS PARAMETERS (
    RECORDS DELIMITED BY NEWLINE
    NOBADFILE NOLOGFILE
    SKIP 1
    FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
    MISSING FIELD VALUES ARE NULL
  )
  LOCATION ('UNComtrade-trade-statistics-official-CAHS-20261206-1852.csv')
)
REJECT LIMIT UNLIMITED;

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE stg_import_raw PURGE';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

-- Staging table: a stored copy of the external table, every column is text.
CREATE TABLE stg_import_raw TABLESPACE importcost_data AS SELECT * FROM ext_import_raw;

-- Evidence: 3375 rows (the raw file has 3376 lines including the header), all columns text.
SELECT COUNT(*) AS staging_rows FROM stg_import_raw;
SELECT COUNT(*) AS columns_all_text FROM user_tab_columns WHERE table_name = 'STG_IMPORT_RAW' AND data_type = 'VARCHAR2';
SELECT ref_year, partner_desc, cmd_code, SUBSTR(cmd_desc,1,40) AS cmd_desc, cif_value, fob_value
FROM   stg_import_raw FETCH FIRST 8 ROWS ONLY;
SELECT COUNT(*) AS fob_empty FROM stg_import_raw WHERE fob_value IS NULL;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;
