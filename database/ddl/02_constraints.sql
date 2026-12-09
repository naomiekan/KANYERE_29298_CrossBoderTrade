-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 02: add and name every constraint (PRIMARY KEY, UNIQUE, FOREIGN KEY, CHECK).
-- Run as NAOMIE_ADMIN inside the PDB, after script 01.
-- Index behind each primary key / unique constraint is stored in IMPORTCOST_IDX.
-- Delete rules: NO ACTION is Oracle's default (no clause written).
-- ON UPDATE CASCADE does not exist in Oracle, so key values are never updated (see data dictionary).

SET ECHO ON
SET LINESIZE 200

-- ---------- CLASSIFICATION ----------
ALTER TABLE classification ADD CONSTRAINT pk_classification
  PRIMARY KEY (classification_code) USING INDEX TABLESPACE importcost_idx;

-- ---------- REPORTING_PERIOD ----------
ALTER TABLE reporting_period ADD CONSTRAINT pk_reporting_period
  PRIMARY KEY (period_year) USING INDEX TABLESPACE importcost_idx;
ALTER TABLE reporting_period ADD CONSTRAINT uq_reporting_period_start_date
  UNIQUE (period_start_date) USING INDEX TABLESPACE importcost_idx;
ALTER TABLE reporting_period ADD CONSTRAINT ck_reporting_period_year
  CHECK (period_year BETWEEN 2000 AND 2100);
ALTER TABLE reporting_period ADD CONSTRAINT ck_reporting_period_start_date
  CHECK (EXTRACT(YEAR FROM period_start_date) = period_year);
-- Rule: classification cannot be deleted while a period uses it (NO ACTION).
ALTER TABLE reporting_period ADD CONSTRAINT fk_reporting_period_classification
  FOREIGN KEY (classification_code) REFERENCES classification (classification_code);

-- ---------- PARTNER ----------
ALTER TABLE partner ADD CONSTRAINT pk_partner
  PRIMARY KEY (partner_code) USING INDEX TABLESPACE importcost_idx;
ALTER TABLE partner ADD CONSTRAINT uq_partner_partner_iso
  UNIQUE (partner_iso) USING INDEX TABLESPACE importcost_idx;
ALTER TABLE partner ADD CONSTRAINT uq_partner_partner_name
  UNIQUE (partner_name) USING INDEX TABLESPACE importcost_idx;
ALTER TABLE partner ADD CONSTRAINT ck_partner_is_aggregate
  CHECK (is_aggregate IN ('Y','N'));
ALTER TABLE partner ADD CONSTRAINT ck_partner_partner_code
  CHECK (partner_code >= 0);

-- ---------- HS_CHAPTER ----------
ALTER TABLE hs_chapter ADD CONSTRAINT pk_hs_chapter
  PRIMARY KEY (chapter_code) USING INDEX TABLESPACE importcost_idx;
ALTER TABLE hs_chapter ADD CONSTRAINT ck_hs_chapter_chapter_code
  CHECK (REGEXP_LIKE(chapter_code, '^[0-9]{2}$'));

-- ---------- HS_CHAPTER_DESCRIPTION ----------
ALTER TABLE hs_chapter_description ADD CONSTRAINT pk_hs_chapter_description
  PRIMARY KEY (classification_code, chapter_code) USING INDEX TABLESPACE importcost_idx;
-- Rule: a description cannot exist without its classification or its chapter (CASCADE).
ALTER TABLE hs_chapter_description ADD CONSTRAINT fk_hs_chapter_description_classification
  FOREIGN KEY (classification_code) REFERENCES classification (classification_code) ON DELETE CASCADE;
ALTER TABLE hs_chapter_description ADD CONSTRAINT fk_hs_chapter_description_hs_chapter
  FOREIGN KEY (chapter_code) REFERENCES hs_chapter (chapter_code) ON DELETE CASCADE;

-- ---------- ESTIMATION_FLAG ----------
ALTER TABLE estimation_flag ADD CONSTRAINT pk_estimation_flag
  PRIMARY KEY (flag_code) USING INDEX TABLESPACE importcost_idx;
ALTER TABLE estimation_flag ADD CONSTRAINT ck_estimation_flag_is_estimated
  CHECK (is_estimated IN ('Y','N'));

-- ---------- IMPORT_RECORD ----------
ALTER TABLE import_record ADD CONSTRAINT pk_import_record
  PRIMARY KEY (import_id) USING INDEX TABLESPACE importcost_idx;
ALTER TABLE import_record ADD CONSTRAINT uq_import_record_period_partner_chapter
  UNIQUE (period_year, partner_code, chapter_code) USING INDEX TABLESPACE importcost_idx;
ALTER TABLE import_record ADD CONSTRAINT ck_import_record_cif_value_usd
  CHECK (cif_value_usd >= 0);
-- Rules: trade history must never be lost (NO ACTION); the flag may be removed (SET NULL).
ALTER TABLE import_record ADD CONSTRAINT fk_import_record_reporting_period
  FOREIGN KEY (period_year) REFERENCES reporting_period (period_year);
ALTER TABLE import_record ADD CONSTRAINT fk_import_record_partner
  FOREIGN KEY (partner_code) REFERENCES partner (partner_code);
ALTER TABLE import_record ADD CONSTRAINT fk_import_record_hs_chapter
  FOREIGN KEY (chapter_code) REFERENCES hs_chapter (chapter_code);
ALTER TABLE import_record ADD CONSTRAINT fk_import_record_estimation_flag
  FOREIGN KEY (estimation_flag) REFERENCES estimation_flag (flag_code) ON DELETE SET NULL;

-- Evidence: status of every constraint (name, type, table, status, validated, delete rule)
COLUMN constraint_name FORMAT A45
COLUMN table_name      FORMAT A24
SELECT constraint_name, constraint_type AS type, table_name, status, validated, delete_rule
FROM   user_constraints
ORDER  BY table_name, constraint_type, constraint_name;
SELECT COUNT(*) AS system_named_constraints FROM user_constraints WHERE constraint_name LIKE 'SYS\_C%' ESCAPE '\';
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;
