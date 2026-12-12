-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Script 05 (Phase VI): views for the audit log and the upcoming holidays.

CREATE OR REPLACE VIEW vw_audit_summary AS
SELECT db_user, table_name, operation, result,
       COUNT(*)         AS attempts,
       MAX(action_time) AS last_attempt
FROM   audit_log
GROUP  BY db_user, table_name, operation, result;

-- Holidays that count as "upcoming": from the first day of the current month to the last day of the next month.
CREATE OR REPLACE VIEW vw_upcoming_holidays AS
SELECT holiday_date,
       TO_CHAR(holiday_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH') AS weekday,
       holiday_name
FROM   holidays
WHERE  holiday_date BETWEEN TRUNC(fn_get_effective_date, 'MM') AND LAST_DAY(ADD_MONTHS(fn_get_effective_date, 1));
