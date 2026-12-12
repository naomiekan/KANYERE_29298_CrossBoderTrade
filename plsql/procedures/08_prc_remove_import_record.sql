-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Procedure 08: removes one import record and returns the value that was removed (OUT parameter).
-- Business rule: records of an aggregate partner (the world total) come from the source and are protected.
-- No COMMIT inside.
-- Errors: ORA-20051 record not found, ORA-20052 record of an aggregate partner cannot be removed.

CREATE OR REPLACE PROCEDURE prc_remove_import_record (
  p_import_id     IN  import_record.import_id%TYPE,
  p_removed_value OUT import_record.cif_value_usd%TYPE
)
IS
  v_is_aggregate        partner.is_aggregate%TYPE;
  e_aggregate_protected EXCEPTION;
BEGIN
  p_removed_value := NULL;
  SELECT ir.cif_value_usd, p.is_aggregate
  INTO   p_removed_value, v_is_aggregate
  FROM   import_record ir
  JOIN   partner p ON p.partner_code = ir.partner_code
  WHERE  ir.import_id = p_import_id
  FOR UPDATE OF ir.cif_value_usd;
  IF v_is_aggregate = 'Y' THEN
    RAISE e_aggregate_protected;
  END IF;
  DELETE FROM import_record WHERE import_id = p_import_id;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    p_removed_value := NULL;
    RAISE_APPLICATION_ERROR(-20051, 'Import record ' || p_import_id || ' was not found.');
  WHEN e_aggregate_protected THEN
    p_removed_value := NULL;
    RAISE_APPLICATION_ERROR(-20052, 'Record ' || p_import_id || ' belongs to a world total and cannot be removed.');
  WHEN OTHERS THEN
    p_removed_value := NULL;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20099, 'prc_remove_import_record failed: ' || SQLERRM);
END prc_remove_import_record;
/
SHOW ERRORS
