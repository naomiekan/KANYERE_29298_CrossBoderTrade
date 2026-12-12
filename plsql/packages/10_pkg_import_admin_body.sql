-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Package 10 (body). Run after script 09 and after the standalone functions and procedures (01 to 08).
-- Explicit cursor with BULK COLLECT ... LIMIT and FORALL: a correction can touch hundreds of rows, and one
-- UPDATE per batch is much faster than one UPDATE per row because it avoids a switch between the PL/SQL
-- engine and the SQL engine for every row.
-- Transaction control: SAVEPOINT / ROLLBACK TO SAVEPOINT; the COMMIT is left to the calling program.

CREATE OR REPLACE PACKAGE BODY pkg_import_admin AS

  -- ---------- private subprograms (not visible outside the package) ----------
  PROCEDURE prc_check_percent (p_percent IN NUMBER) IS
  BEGIN
    IF p_percent IS NULL OR ABS(p_percent) > c_max_percent THEN
      RAISE e_invalid_percent;
    END IF;
  END prc_check_percent;

  FUNCTION fn_partner_year_has_records (
    p_partner_code IN partner.partner_code%TYPE,
    p_period_year  IN reporting_period.period_year%TYPE
  ) RETURN BOOLEAN IS
    v_count PLS_INTEGER;
  BEGIN
    SELECT COUNT(*) INTO v_count FROM import_record
    WHERE  partner_code = p_partner_code AND period_year = p_period_year;
    RETURN v_count > 0;
  END fn_partner_year_has_records;

  -- ---------- public: bulk correction ----------
  PROCEDURE prc_adjust_partner_year (
    p_partner_code IN  partner.partner_code%TYPE,
    p_period_year  IN  reporting_period.period_year%TYPE,
    p_percent      IN  NUMBER,
    p_rows_updated OUT PLS_INTEGER
  ) IS
    CURSOR cur_records IS
      SELECT import_id, cif_value_usd
      FROM   import_record
      WHERE  partner_code = p_partner_code
      AND    period_year  = p_period_year
      FOR UPDATE;

    TYPE t_id_tab  IS TABLE OF import_record.import_id%TYPE;
    TYPE t_val_tab IS TABLE OF import_record.cif_value_usd%TYPE;
    v_ids            t_id_tab;
    v_values         t_val_tab;
    v_sp_set         BOOLEAN := FALSE;
    e_value_too_large EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_value_too_large, -1438);
  BEGIN
    p_rows_updated := 0;
    prc_check_percent(p_percent);
    IF NOT fn_partner_year_has_records(p_partner_code, p_period_year) THEN
      RAISE e_no_records;
    END IF;

    SAVEPOINT sp_adjust;
    v_sp_set := TRUE;

    OPEN cur_records;
    LOOP
      FETCH cur_records BULK COLLECT INTO v_ids, v_values LIMIT c_batch_size;
      EXIT WHEN v_ids.COUNT = 0;
      FOR i IN 1 .. v_values.COUNT LOOP
        v_values(i) := ROUND(v_values(i) * (1 + p_percent / 100), 3);
      END LOOP;
      FORALL i IN 1 .. v_ids.COUNT
        UPDATE import_record SET cif_value_usd = v_values(i) WHERE import_id = v_ids(i);
      p_rows_updated := p_rows_updated + SQL%ROWCOUNT;
    END LOOP;
    CLOSE cur_records;
  EXCEPTION
    WHEN e_invalid_percent THEN
      p_rows_updated := 0;
      RAISE_APPLICATION_ERROR(-20061, 'Invalid percentage: it must be between -' || c_max_percent || ' and ' || c_max_percent || '.');
    WHEN e_no_records THEN
      p_rows_updated := 0;
      RAISE_APPLICATION_ERROR(-20062, 'Partner ' || p_partner_code || ' has no import records in year ' || p_period_year || '.');
    WHEN e_value_too_large OR VALUE_ERROR THEN
      IF cur_records%ISOPEN THEN CLOSE cur_records; END IF;
      IF v_sp_set THEN ROLLBACK TO sp_adjust; END IF;
      p_rows_updated := 0;
      RAISE_APPLICATION_ERROR(-20063, 'A corrected value is too large for the column. No record was changed.');
    WHEN OTHERS THEN
      IF cur_records%ISOPEN THEN CLOSE cur_records; END IF;
      IF v_sp_set THEN ROLLBACK TO sp_adjust; END IF;
      p_rows_updated := 0;
      IF SQLCODE BETWEEN -20999 AND -20000 THEN
        RAISE;
      END IF;
      RAISE_APPLICATION_ERROR(-20099, 'prc_adjust_partner_year failed: ' || SQLERRM);
  END prc_adjust_partner_year;

  -- ---------- public: one unit of work ----------
  PROCEDURE prc_add_partner_with_record (
    p_partner_code  IN  partner.partner_code%TYPE,
    p_partner_iso   IN  partner.partner_iso%TYPE,
    p_partner_name  IN  partner.partner_name%TYPE,
    p_period_year   IN  reporting_period.period_year%TYPE,
    p_chapter_code  IN  hs_chapter.chapter_code%TYPE,
    p_cif_value_usd IN  import_record.cif_value_usd%TYPE,
    p_import_id     OUT import_record.import_id%TYPE
  ) IS
    v_sp_set BOOLEAN := FALSE;
  BEGIN
    p_import_id := NULL;
    SAVEPOINT sp_partner_record;
    v_sp_set := TRUE;
    prc_add_partner(p_partner_code, p_partner_iso, p_partner_name, 'N');
    prc_add_import_record(p_period_year, p_partner_code, p_chapter_code, p_cif_value_usd, 0, p_import_id);
  EXCEPTION
    WHEN OTHERS THEN
      IF v_sp_set THEN ROLLBACK TO sp_partner_record; END IF;
      p_import_id := NULL;
      IF SQLCODE BETWEEN -20999 AND -20000 THEN
        RAISE;
      END IF;
      RAISE_APPLICATION_ERROR(-20099, 'prc_add_partner_with_record failed: ' || SQLERRM);
  END prc_add_partner_with_record;

  -- ---------- public: growth rate with a window function (LAG) ----------
  FUNCTION fn_get_growth_rate (
    p_partner_code IN partner.partner_code%TYPE,
    p_period_year  IN reporting_period.period_year%TYPE
  ) RETURN NUMBER IS
    v_growth NUMBER;
  BEGIN
    SELECT growth_pct
    INTO   v_growth
    FROM  (SELECT period_year,
                  ROUND((total_usd - LAG(total_usd) OVER (ORDER BY period_year))
                        / NULLIF(LAG(total_usd) OVER (ORDER BY period_year), 0) * 100, 2) AS growth_pct
           FROM  (SELECT period_year, SUM(cif_value_usd) AS total_usd
                  FROM   import_record
                  WHERE  partner_code = p_partner_code
                  GROUP  BY period_year))
    WHERE  period_year = p_period_year;
    RETURN v_growth;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20064, 'No data for partner ' || p_partner_code || ' in year ' || p_period_year || ', so no growth rate exists.');
    WHEN OTHERS THEN
      IF SQLCODE BETWEEN -20999 AND -20000 THEN
        RAISE;
      END IF;
      RAISE_APPLICATION_ERROR(-20099, 'fn_get_growth_rate failed: ' || SQLERRM);
  END fn_get_growth_rate;

END pkg_import_admin;
/
SHOW ERRORS
