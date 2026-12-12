-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Procedure 07: corrects the CIF value of one record. The IN OUT parameter carries the NEW value in
-- and gives the OLD value back, so the caller can log what was replaced.
-- The row is locked (FOR UPDATE) before it is changed. No COMMIT inside.
-- Errors: ORA-20040 invalid new value, ORA-20041 record not found.

CREATE OR REPLACE PROCEDURE prc_update_import_value (
  p_import_id     IN     import_record.import_id%TYPE,
  p_cif_value_usd IN OUT import_record.cif_value_usd%TYPE
)
IS
  v_new_value     import_record.cif_value_usd%TYPE;
  v_old_value     import_record.cif_value_usd%TYPE;
  e_invalid_value EXCEPTION;
BEGIN
  v_new_value := p_cif_value_usd;
  IF v_new_value IS NULL OR v_new_value < 0 THEN
    RAISE e_invalid_value;
  END IF;
  SELECT cif_value_usd INTO v_old_value FROM import_record WHERE import_id = p_import_id FOR UPDATE;
  UPDATE import_record SET cif_value_usd = v_new_value WHERE import_id = p_import_id;
  p_cif_value_usd := v_old_value;
EXCEPTION
  WHEN e_invalid_value THEN
    RAISE_APPLICATION_ERROR(-20040, 'The new CIF value must be a number that is 0 or more.');
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20041, 'Import record ' || p_import_id || ' was not found.');
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20099, 'prc_update_import_value failed: ' || SQLERRM);
END prc_update_import_value;
/
SHOW ERRORS
