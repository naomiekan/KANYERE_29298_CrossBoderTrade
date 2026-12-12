-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Procedure 06: adds one import record and returns its new key (OUT parameter).
-- Uses fn_is_valid_chapter. No COMMIT inside: the caller commits or rolls back.
-- Errors: ORA-20030 invalid value, ORA-20031 duplicate (year, partner, chapter),
--         ORA-20032 year, partner or flag does not exist, ORA-20033 invalid chapter.

CREATE OR REPLACE PROCEDURE prc_add_import_record (
  p_period_year     IN  import_record.period_year%TYPE,
  p_partner_code    IN  import_record.partner_code%TYPE,
  p_chapter_code    IN  import_record.chapter_code%TYPE,
  p_cif_value_usd   IN  import_record.cif_value_usd%TYPE,
  p_estimation_flag IN  import_record.estimation_flag%TYPE,
  p_import_id       OUT import_record.import_id%TYPE
)
IS
  e_invalid_value   EXCEPTION;
  e_invalid_chapter EXCEPTION;
  e_parent_missing  EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_parent_missing, -2291);
BEGIN
  p_import_id := NULL;
  IF p_cif_value_usd IS NULL OR p_cif_value_usd < 0 THEN
    RAISE e_invalid_value;
  END IF;
  IF fn_is_valid_chapter(p_chapter_code) = 'N' THEN
    RAISE e_invalid_chapter;
  END IF;
  INSERT INTO import_record (period_year, partner_code, chapter_code, cif_value_usd, estimation_flag)
  VALUES (p_period_year, p_partner_code, p_chapter_code, p_cif_value_usd, p_estimation_flag)
  RETURNING import_id INTO p_import_id;
EXCEPTION
  WHEN e_invalid_value THEN
    RAISE_APPLICATION_ERROR(-20030, 'The CIF value must be a number that is 0 or more.');
  WHEN e_invalid_chapter THEN
    RAISE_APPLICATION_ERROR(-20033, 'Chapter ' || p_chapter_code || ' is not a valid HS chapter.');
  WHEN DUP_VAL_ON_INDEX THEN
    RAISE_APPLICATION_ERROR(-20031, 'A record already exists for year ' || p_period_year || ', partner ' || p_partner_code || ' and chapter ' || p_chapter_code || '.');
  WHEN e_parent_missing THEN
    RAISE_APPLICATION_ERROR(-20032, 'The year, the partner or the estimation flag does not exist.');
  WHEN OTHERS THEN
    p_import_id := NULL;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20099, 'prc_add_import_record failed: ' || SQLERRM);
END prc_add_import_record;
/
SHOW ERRORS
