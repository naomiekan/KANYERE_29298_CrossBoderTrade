-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Procedure 05: adds a partner (country or aggregate). All parameters are IN.
-- No COMMIT inside: the caller decides when the unit of work is complete.
-- Errors: ORA-20020 missing value, ORA-20021 duplicate code, ISO code or name, ORA-20022 broken data rule.

CREATE OR REPLACE PROCEDURE prc_add_partner (
  p_partner_code IN partner.partner_code%TYPE,
  p_partner_iso  IN partner.partner_iso%TYPE,
  p_partner_name IN partner.partner_name%TYPE,
  p_is_aggregate IN partner.is_aggregate%TYPE DEFAULT 'N'
)
IS
  e_missing_value   EXCEPTION;
  e_check_violation EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_check_violation, -2290);
BEGIN
  IF p_partner_code IS NULL OR p_partner_iso IS NULL OR p_partner_name IS NULL THEN
    RAISE e_missing_value;
  END IF;
  INSERT INTO partner (partner_code, partner_iso, partner_name, is_aggregate)
  VALUES (p_partner_code, p_partner_iso, p_partner_name, p_is_aggregate);
EXCEPTION
  WHEN e_missing_value THEN
    RAISE_APPLICATION_ERROR(-20020, 'The partner code, ISO code and name are all required.');
  WHEN DUP_VAL_ON_INDEX THEN
    RAISE_APPLICATION_ERROR(-20021, 'A partner with this code, ISO code or name already exists.');
  WHEN e_check_violation THEN
    RAISE_APPLICATION_ERROR(-20022, 'A data rule was broken: the code must be 0 or more and is_aggregate must be Y or N.');
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20099, 'prc_add_partner failed: ' || SQLERRM);
END prc_add_partner;
/
SHOW ERRORS
