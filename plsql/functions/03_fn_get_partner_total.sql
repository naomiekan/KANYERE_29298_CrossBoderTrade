-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Function 03: calculation. Total CIF value (USD) imported from one partner in one year.
-- Called from: fn_get_world_share and from reports.
-- Returns 0 if the partner exists but has no record in that year.
-- Errors: ORA-20012 if the partner does not exist.

CREATE OR REPLACE FUNCTION fn_get_partner_total (
  p_partner_code IN partner.partner_code%TYPE,
  p_period_year  IN reporting_period.period_year%TYPE
) RETURN import_record.cif_value_usd%TYPE
IS
  v_exists            PLS_INTEGER;
  v_total             import_record.cif_value_usd%TYPE;
  e_partner_not_found EXCEPTION;
BEGIN
  SELECT COUNT(*) INTO v_exists FROM partner WHERE partner_code = p_partner_code;
  IF v_exists = 0 THEN
    RAISE e_partner_not_found;
  END IF;
  SELECT NVL(SUM(cif_value_usd), 0)
  INTO   v_total
  FROM   import_record
  WHERE  partner_code = p_partner_code
  AND    period_year  = p_period_year;
  RETURN v_total;
EXCEPTION
  WHEN e_partner_not_found THEN
    RAISE_APPLICATION_ERROR(-20012, 'Partner ' || p_partner_code || ' does not exist.');
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20099, 'fn_get_partner_total failed: ' || SQLERRM);
END fn_get_partner_total;
/
SHOW ERRORS
