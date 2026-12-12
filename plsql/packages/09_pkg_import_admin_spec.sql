-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Package 09 (specification): yearly data maintenance for the import data.
-- Public: prc_adjust_partner_year (bulk correction), prc_add_partner_with_record (one unit of work),
--         fn_get_growth_rate (year on year growth).
-- Hidden (private, only in the body): prc_check_percent, fn_partner_year_has_records.
-- Values that may change are constants here, not written inside the code.

CREATE OR REPLACE PACKAGE pkg_import_admin AS
  c_max_percent     CONSTANT NUMBER       := 100;  -- largest correction allowed in one call (percent)
  c_batch_size      CONSTANT PLS_INTEGER  := 500;  -- rows fetched at a time by the bulk cursor

  e_invalid_percent EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_invalid_percent, -20061);
  e_no_records      EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_no_records, -20062);

  -- Applies a percentage correction to every record of one partner in one year.
  -- OUT p_rows_updated returns the number of records changed. No COMMIT inside.
  PROCEDURE prc_adjust_partner_year (
    p_partner_code IN  partner.partner_code%TYPE,
    p_period_year  IN  reporting_period.period_year%TYPE,
    p_percent      IN  NUMBER,
    p_rows_updated OUT PLS_INTEGER
  );

  -- Creates a partner and its first import record as ONE unit: both succeed or neither is kept.
  PROCEDURE prc_add_partner_with_record (
    p_partner_code  IN  partner.partner_code%TYPE,
    p_partner_iso   IN  partner.partner_iso%TYPE,
    p_partner_name  IN  partner.partner_name%TYPE,
    p_period_year   IN  reporting_period.period_year%TYPE,
    p_chapter_code  IN  hs_chapter.chapter_code%TYPE,
    p_cif_value_usd IN  import_record.cif_value_usd%TYPE,
    p_import_id     OUT import_record.import_id%TYPE
  );

  -- Year on year growth (percent) of the total imported from a partner; NULL for its first year.
  FUNCTION fn_get_growth_rate (
    p_partner_code IN partner.partner_code%TYPE,
    p_period_year  IN reporting_period.period_year%TYPE
  ) RETURN NUMBER;
END pkg_import_admin;
/
SHOW ERRORS
