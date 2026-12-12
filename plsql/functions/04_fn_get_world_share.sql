-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Function 04: calculation. Share (in percent) of the world total of a year that comes from one partner.
-- Called from: reports that compare partners. The world total is the sum of the partners flagged
-- is_aggregate = 'Y', so no partner code is written in the code.
-- Errors: ORA-20012 (unknown partner, raised by fn_get_partner_total) and ORA-20013 (no world total for the year).

CREATE OR REPLACE FUNCTION fn_get_world_share (
  p_partner_code IN partner.partner_code%TYPE,
  p_period_year  IN reporting_period.period_year%TYPE
) RETURN NUMBER
IS
  v_partner_total import_record.cif_value_usd%TYPE;
  v_world_total   import_record.cif_value_usd%TYPE;
BEGIN
  v_partner_total := fn_get_partner_total(p_partner_code, p_period_year);
  SELECT NVL(SUM(ir.cif_value_usd), 0)
  INTO   v_world_total
  FROM   import_record ir
  JOIN   partner p ON p.partner_code = ir.partner_code
  WHERE  p.is_aggregate = 'Y'
  AND    ir.period_year = p_period_year;
  RETURN ROUND(v_partner_total / v_world_total * 100, 2);
EXCEPTION
  WHEN ZERO_DIVIDE THEN
    RAISE_APPLICATION_ERROR(-20013, 'No world total is recorded for year ' || p_period_year || ', so a share cannot be calculated.');
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20099, 'fn_get_world_share failed: ' || SQLERRM);
END fn_get_world_share;
/
SHOW ERRORS
