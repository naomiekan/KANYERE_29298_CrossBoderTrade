-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 03 (Phase VI): COMPOUND trigger on IMPORT_RECORD (the largest table, loaded and changed in bulk).
-- Why a compound trigger: one statement can touch thousands of rows.
--   BEFORE STATEMENT : the rule is checked ONCE per statement (a DENIED attempt is logged once and the statement is cancelled).
--   AFTER EACH ROW   : only counts the rows (cheap, no logging and no query on the table, so no mutating-table error).
--   AFTER STATEMENT  : ONE audit row with the number of rows changed.
-- With simple triggers only, a row-level trigger would write one audit row per row (thousands of rows for a bulk load),
-- and a statement-level trigger could not know how many rows were affected.

CREATE OR REPLACE TRIGGER trg_import_record_rule
FOR INSERT OR UPDATE OR DELETE ON import_record
COMPOUND TRIGGER
  v_rows      PLS_INTEGER := 0;
  v_operation VARCHAR2(10);

  BEFORE STATEMENT IS
  BEGIN
    v_rows := 0;
    v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
    prc_check_rule('IMPORT_RECORD', v_operation);
  END BEFORE STATEMENT;

  AFTER EACH ROW IS
  BEGIN
    v_rows := v_rows + 1;
  END AFTER EACH ROW;

  AFTER STATEMENT IS
  BEGIN
    prc_write_audit('IMPORT_RECORD', v_operation, 'ALLOWED', 'Weekend and not a holiday', v_rows);
  END AFTER STATEMENT;
END trg_import_record_rule;
/
SHOW ERRORS
