-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 04 (Phase VI): SIMPLE statement-level triggers on the six other protected tables.
-- Each one calls prc_enforce_rule: forbidden action -> DENIED is logged and a clear error is raised;
-- allowed action -> ALLOWED is logged. The audit row is written in an autonomous transaction.

CREATE OR REPLACE TRIGGER trg_partner_rule
BEFORE INSERT OR UPDATE OR DELETE ON partner
DECLARE
  v_operation VARCHAR2(10);
BEGIN
  v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  prc_enforce_rule('PARTNER', v_operation);
END trg_partner_rule;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_reporting_period_rule
BEFORE INSERT OR UPDATE OR DELETE ON reporting_period
DECLARE
  v_operation VARCHAR2(10);
BEGIN
  v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  prc_enforce_rule('REPORTING_PERIOD', v_operation);
END trg_reporting_period_rule;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_hs_chapter_rule
BEFORE INSERT OR UPDATE OR DELETE ON hs_chapter
DECLARE
  v_operation VARCHAR2(10);
BEGIN
  v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  prc_enforce_rule('HS_CHAPTER', v_operation);
END trg_hs_chapter_rule;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_hs_chapter_description_rule
BEFORE INSERT OR UPDATE OR DELETE ON hs_chapter_description
DECLARE
  v_operation VARCHAR2(10);
BEGIN
  v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  prc_enforce_rule('HS_CHAPTER_DESCRIPTION', v_operation);
END trg_hs_chapter_description_rule;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_estimation_flag_rule
BEFORE INSERT OR UPDATE OR DELETE ON estimation_flag
DECLARE
  v_operation VARCHAR2(10);
BEGIN
  v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  prc_enforce_rule('ESTIMATION_FLAG', v_operation);
END trg_estimation_flag_rule;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_classification_rule
BEFORE INSERT OR UPDATE OR DELETE ON classification
DECLARE
  v_operation VARCHAR2(10);
BEGIN
  v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  prc_enforce_rule('CLASSIFICATION', v_operation);
END trg_classification_rule;
/
SHOW ERRORS

