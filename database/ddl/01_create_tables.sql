-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 01: create the sequence and the 7 tables (columns, data types, NOT NULL, DEFAULT).
-- Run as NAOMIE_ADMIN inside the PDB. Parent tables first, child tables after.
-- Keys, UNIQUE, CHECK and FOREIGN KEY constraints are added in script 02.
-- Every NOT NULL constraint is named (nn_<table>_<column>) so no SYS_C names appear.

SET ECHO ON
SET LINESIZE 200
SHOW CON_NAME
SHOW USER

-- Surrogate key generator for IMPORT_RECORD (identity-like behaviour through a column DEFAULT).
CREATE SEQUENCE seq_import_record START WITH 1 INCREMENT BY 1 CACHE 100 NOCYCLE;

-- 1. CLASSIFICATION: HS classification versions used by UN Comtrade (parent)
CREATE TABLE classification (
  classification_code  VARCHAR2(10)  CONSTRAINT nn_classification_code NOT NULL,
  description          VARCHAR2(60)
) TABLESPACE importcost_data;

-- 2. REPORTING_PERIOD: the years in the data and the HS version used each year
CREATE TABLE reporting_period (
  period_year          NUMBER(4)     CONSTRAINT nn_reporting_period_year NOT NULL,
  period_start_date    DATE          CONSTRAINT nn_reporting_period_start NOT NULL,
  classification_code  VARCHAR2(10)  CONSTRAINT nn_reporting_period_class NOT NULL
) TABLESPACE importcost_data;

-- 3. PARTNER: partner countries and the world total
CREATE TABLE partner (
  partner_code         NUMBER(5)     CONSTRAINT nn_partner_code NOT NULL,
  partner_iso          VARCHAR2(3)   CONSTRAINT nn_partner_iso NOT NULL,
  partner_name         VARCHAR2(80)  CONSTRAINT nn_partner_name NOT NULL,
  is_aggregate         CHAR(1)       DEFAULT 'N' CONSTRAINT nn_partner_is_aggregate NOT NULL
) TABLESPACE importcost_data;

-- 4. HS_CHAPTER: product chapters (2-digit HS codes)
CREATE TABLE hs_chapter (
  chapter_code         VARCHAR2(2)   CONSTRAINT nn_hs_chapter_code NOT NULL
) TABLESPACE importcost_data;

-- 5. HS_CHAPTER_DESCRIPTION: wording of each chapter in each HS version (junction table)
CREATE TABLE hs_chapter_description (
  classification_code  VARCHAR2(10)  CONSTRAINT nn_hs_desc_class NOT NULL,
  chapter_code         VARCHAR2(2)   CONSTRAINT nn_hs_desc_chapter NOT NULL,
  description          VARCHAR2(500) CONSTRAINT nn_hs_desc_description NOT NULL
) TABLESPACE importcost_data;

-- 6. ESTIMATION_FLAG: meaning of the estimation code
CREATE TABLE estimation_flag (
  flag_code            NUMBER(1)     CONSTRAINT nn_estimation_flag_code NOT NULL,
  is_estimated         CHAR(1)       CONSTRAINT nn_estimation_flag_is_est NOT NULL,
  flag_meaning         VARCHAR2(100)
) TABLESPACE importcost_data;

-- 7. IMPORT_RECORD: imports of one chapter from one partner in one year (fact table)
CREATE TABLE import_record (
  import_id            NUMBER(10)    DEFAULT seq_import_record.NEXTVAL CONSTRAINT nn_import_record_id NOT NULL,
  period_year          NUMBER(4)     CONSTRAINT nn_import_record_year NOT NULL,
  partner_code         NUMBER(5)     CONSTRAINT nn_import_record_partner NOT NULL,
  chapter_code         VARCHAR2(2)   CONSTRAINT nn_import_record_chapter NOT NULL,
  cif_value_usd        NUMBER(18,3)  CONSTRAINT nn_import_record_cif NOT NULL,
  estimation_flag      NUMBER(1),
  loaded_at            DATE          DEFAULT SYSDATE CONSTRAINT nn_import_record_loaded_at NOT NULL
) TABLESPACE importcost_data;

COMMENT ON TABLE classification IS 'HS classification versions (H4, H6) used in the UN Comtrade file';
COMMENT ON TABLE reporting_period IS 'Years covered by the data and the HS version used in each year';
COMMENT ON TABLE partner IS 'Partner countries of Rwanda imports, plus the world total (aggregate)';
COMMENT ON TABLE hs_chapter IS 'HS product chapters, 2-digit codes 01 to 97';
COMMENT ON TABLE hs_chapter_description IS 'Official wording of each HS chapter in each HS version';
COMMENT ON TABLE estimation_flag IS 'Meaning of the estimation code attached to an import record';
COMMENT ON TABLE import_record IS 'Rwanda imports (CIF value in USD) per year, partner and HS chapter';

-- Evidence: tables and the tablespace they are stored in
SELECT table_name, tablespace_name FROM user_tables ORDER BY table_name;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;
