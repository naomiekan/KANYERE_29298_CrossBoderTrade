-- ============================================================
-- Capstone Project: Cross-Border Trade and Import Cost Intelligence System
-- Student name : Kanyere Kambasu Naomie
-- Student ID   : 29298
-- Group        : c
-- Project name : importcost
-- PDB          : c_29298_naomie_importcost_db
-- Course       : INSY 8311, Database Development with PL/SQL
-- ============================================================
-- Queries 06: the audit log (Phase VI). Run as NAOMIE_ADMIN (or AUD_REVIEWER on the same tables).

SET LINESIZE 250
SET PAGESIZE 100
COLUMN db_user FORMAT A14
COLUMN table_name FORMAT A24
COLUMN reason FORMAT A38
COLUMN action_time FORMAT A19

PROMPT === Q1. Every attempt, allowed or denied, with the user name
SELECT audit_id, db_user, TO_CHAR(action_time, 'YYYY-MM-DD HH24:MI:SS') AS action_time,
       TO_CHAR(check_date, 'YYYY-MM-DD') AS check_date, test_mode, table_name, operation, result, reason, rows_affected
FROM   audit_log
ORDER  BY audit_id;

PROMPT === Q2. Summary by user, table, operation and result
SELECT * FROM vw_audit_summary ORDER BY db_user, table_name, operation, result;

PROMPT === Q3. Denied attempts only
SELECT db_user, table_name, operation, reason, TO_CHAR(action_time, 'YYYY-MM-DD HH24:MI:SS') AS action_time
FROM   audit_log WHERE result = 'DENIED' ORDER BY audit_id;

PROMPT === Q4. Number of allowed and denied attempts per user
SELECT db_user, result, COUNT(*) AS attempts FROM audit_log GROUP BY db_user, result ORDER BY db_user, result;

PROMPT === Q5. Changes of the test date (who changed the clock, and when)
SELECT db_user, TO_CHAR(action_time, 'YYYY-MM-DD HH24:MI:SS') AS action_time, reason FROM audit_log WHERE table_name = 'RULE_CLOCK' ORDER BY audit_id;
