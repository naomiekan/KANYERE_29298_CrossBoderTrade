-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Function 02: lookup. Returns the wording of an HS chapter in the HS version used in a given year.
-- Called from: reports and analytics that show product names. The wording changes between H4 and H6,
-- so the year decides which description is returned.
-- Errors: ORA-20011 if the chapter or the year does not exist.

CREATE OR REPLACE FUNCTION fn_get_chapter_description (
  p_chapter_code IN hs_chapter_description.chapter_code%TYPE,
  p_period_year  IN reporting_period.period_year%TYPE
) RETURN hs_chapter_description.description%TYPE
IS
  v_description hs_chapter_description.description%TYPE;
BEGIN
  SELECT d.description
  INTO   v_description
  FROM   reporting_period rp
  JOIN   hs_chapter_description d ON d.classification_code = rp.classification_code
  WHERE  rp.period_year = p_period_year
  AND    d.chapter_code = p_chapter_code;
  RETURN v_description;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20011, 'No description found for chapter ' || p_chapter_code || ' in year ' || p_period_year || '.');
  WHEN TOO_MANY_ROWS THEN
    RAISE_APPLICATION_ERROR(-20011, 'More than one description found for chapter ' || p_chapter_code || ' in year ' || p_period_year || '.');
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20099, 'fn_get_chapter_description failed: ' || SQLERRM);
END fn_get_chapter_description;
/
SHOW ERRORS
