-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Package 11 (specification): code that is safe against SQL injection.
-- fn_search_partner : searches partners by name with a bind variable (no string concatenation).
-- prc_count_rows    : counts the rows of a table chosen by name; the name goes through a white list and DBMS_ASSERT.
-- Errors: ORA-20910 table not allowed, ORA-20911 search text too long.

CREATE OR REPLACE PACKAGE pkg_secure_search AS
  c_max_name_length CONSTANT PLS_INTEGER := 80;
  FUNCTION fn_search_partner (p_name IN VARCHAR2) RETURN SYS_REFCURSOR;
  PROCEDURE prc_count_rows (p_table_name IN VARCHAR2, p_row_count OUT NUMBER);
END pkg_secure_search;
/
SHOW ERRORS
