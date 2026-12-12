-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Function 01: validation. Returns 'Y' if the HS chapter code is well formed (2 digits) and exists, else 'N'.
-- Called from: prc_add_import_record (checks the chapter before inserting a record).
-- Returns 'Y'/'N' (not BOOLEAN) so that it can also be used in SQL queries.
-- Errors: a bad or unknown code is not an error, it returns 'N'. Any unexpected Oracle error becomes ORA-20010.

CREATE OR REPLACE FUNCTION fn_is_valid_chapter (
  p_chapter_code IN hs_chapter.chapter_code%TYPE
) RETURN VARCHAR2
IS
  v_count PLS_INTEGER;
BEGIN
  IF p_chapter_code IS NULL OR REGEXP_INSTR(p_chapter_code, '^[0-9]{2}$') = 0 THEN
    RETURN 'N';
  END IF;
  SELECT COUNT(*) INTO v_count FROM hs_chapter WHERE chapter_code = p_chapter_code;
  RETURN CASE WHEN v_count > 0 THEN 'Y' ELSE 'N' END;
EXCEPTION
  WHEN VALUE_ERROR THEN
    RETURN 'N';
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20010, 'fn_is_valid_chapter failed: ' || SQLERRM);
END fn_is_valid_chapter;
/
SHOW ERRORS
