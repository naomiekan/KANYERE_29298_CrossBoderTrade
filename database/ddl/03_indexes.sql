-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 03: indexes. Every foreign key column is indexed, and every index is stored in IMPORTCOST_IDX.
-- Run as NAOMIE_ADMIN inside the PDB, after script 02.
-- Primary key and unique constraints already created their own indexes in script 02.

SET ECHO ON
SET LINESIZE 200

-- FK reporting_period.classification_code: join and delete check on CLASSIFICATION
CREATE INDEX idx_reporting_period_classification_code
  ON reporting_period (classification_code) TABLESPACE importcost_idx;

-- FK hs_chapter_description.chapter_code: the primary key starts with classification_code,
-- so chapter_code needs its own index (CASCADE deletes from HS_CHAPTER scan this table)
CREATE INDEX idx_hs_chapter_description_chapter_code
  ON hs_chapter_description (chapter_code) TABLESPACE importcost_idx;

-- FK import_record.chapter_code: totals per product chapter
CREATE INDEX idx_import_record_chapter_code
  ON import_record (chapter_code) TABLESPACE importcost_idx;

-- FK import_record.estimation_flag: find estimated records, SET NULL on delete
CREATE INDEX idx_import_record_estimation_flag
  ON import_record (estimation_flag) TABLESPACE importcost_idx;

-- Composite index: FK partner_code (leading column) plus the year, for "imports of a partner in a year"
CREATE INDEX idx_import_record_partner_year
  ON import_record (partner_code, period_year) TABLESPACE importcost_idx;

-- Function-based index: case-insensitive search of a partner by name
CREATE INDEX idx_partner_upper_name
  ON partner (UPPER(partner_name)) TABLESPACE importcost_idx;

-- FK import_record.period_year is already covered: it is the first column of the unique index
-- uq_import_record_period_partner_chapter.

-- Evidence: every index with its table, columns, uniqueness and tablespace
COLUMN index_name FORMAT A45
COLUMN table_name FORMAT A24
SELECT index_name, table_name, uniqueness, tablespace_name
FROM   user_indexes
ORDER  BY table_name, index_name;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;
