-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Package 12 (body).

CREATE OR REPLACE PACKAGE BODY pkg_secure_search AS

  FUNCTION fn_search_partner (p_name IN VARCHAR2) RETURN SYS_REFCURSOR IS
    v_cursor  SYS_REFCURSOR;
    v_pattern VARCHAR2(200);
  BEGIN
    IF LENGTH(p_name) > c_max_name_length THEN
      RAISE_APPLICATION_ERROR(-20911, 'The search text is too long (maximum ' || c_max_name_length || ' characters).');
    END IF;
    v_pattern := '%' || REPLACE(REPLACE(REPLACE(UPPER(p_name), '\', '\\'), '%', '\%'), '_', '\_') || '%';
    OPEN v_cursor FOR
      SELECT partner_code, partner_name
      FROM   partner
      WHERE  UPPER(partner_name) LIKE v_pattern ESCAPE '\'
      ORDER  BY partner_name;
    RETURN v_cursor;
  END fn_search_partner;

  PROCEDURE prc_count_rows (p_table_name IN VARCHAR2, p_row_count OUT NUMBER) IS
    v_name VARCHAR2(128);
  BEGIN
    p_row_count := NULL;
    IF UPPER(TRIM(p_table_name)) NOT IN ('CLASSIFICATION', 'REPORTING_PERIOD', 'PARTNER', 'HS_CHAPTER',
                                         'HS_CHAPTER_DESCRIPTION', 'ESTIMATION_FLAG', 'IMPORT_RECORD', 'HOLIDAYS') THEN
      RAISE_APPLICATION_ERROR(-20910, 'This table is not allowed.');
    END IF;
    v_name := DBMS_ASSERT.SIMPLE_SQL_NAME(UPPER(TRIM(p_table_name)));
    EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM ' || v_name INTO p_row_count;
  EXCEPTION
    WHEN OTHERS THEN
      p_row_count := NULL;
      IF SQLCODE BETWEEN -20999 AND -20000 THEN
        RAISE;
      END IF;
      RAISE_APPLICATION_ERROR(-20910, 'This table is not allowed or the name is not valid.');
  END prc_count_rows;

END pkg_secure_search;
/
SHOW ERRORS
