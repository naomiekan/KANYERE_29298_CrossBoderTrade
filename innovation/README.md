# Innovation: Streamlit user interface connected to the Oracle PDB

**Option chosen:** user interface (the option named in Phase 0).
**Tool changed:** Phase 0 planned Oracle APEX. I used a Python web app (Streamlit) instead, because APEX needs a separate installation
of APEX and ORDS on the database server, while a Python app connects to my existing PDB with a normal Oracle driver and
can be run and explained line by line. The option (a user interface that calls my PL/SQL procedures) is the same.

**Tool and versions** (fill in the output of the commands after installing):
- Python: `<output of: python --version>`
- Streamlit: `<output of: streamlit --version>`
- python-oracledb: `<output of: pip show oracledb>` (thin mode: no Oracle Client needed)
- Database: Oracle Database 21c Enterprise Edition, PDB `c_29298_naomie_importcost_db`

## What the app does

| Tab | What the user sees or does | What it uses in the database |
|---|---|---|
| Dashboard | Imports by partner for a year, trend by year, ten largest chapters | Views `vw_partner_year_total`, `vw_import_report` |
| Add or correct a record | Adds a record, corrects a value, shows the old value | Procedures `prc_add_import_record`, `prc_update_import_value` |
| Partner figures | Total imported, share of the world total, growth | Functions `fn_get_partner_total`, `fn_get_world_share`, `pkg_import_admin.fn_get_growth_rate` |
| Audit log | Attempts per user, last attempts including DENIED ones | Table `audit_log` (only the auditor account can read it) |

The banner at the top shows the connected user, the PDB name and today's rule status (`fn_check_restriction`).

## How the app stays safe

- **Business rules stay in PL/SQL.** The app never runs INSERT, UPDATE or DELETE itself. It calls the procedures, and the triggers of Phase VI still
  run. On a weekday or holiday the database answers `ORA-20901` or `ORA-20902`, the app shows that message, and the attempt is written to the audit log.
- **Least privilege.** The app works with `emp_clerk` (employee), `emp_analyst` (read only) or `aud_reviewer` (auditor). It refuses to connect as `sys`, `system`, `naomie_admin` or `pdbadmin`.
- **No secret in the code.** The password is typed in the sidebar at run time and is never written in a file. `.gitignore` excludes `.env` files.
- **No SQL built from user input.** Every value goes through bind variables (`:p`, `:y`, ...), and the list of tables and columns is fixed in the code.

## Prepare the database (once, as `naomie_admin`)

```sql
@database/security/01_roles_users_grants.sql
@database/security/02_innovation_grants.sql
```

## Install and run

```
cd innovation
pip install -r requirements.txt
streamlit run app.py
```
The browser opens at `http://localhost:8501`. In the sidebar keep host `localhost`, port `1521`, service `c_29298_naomie_importcost_db`, then type the user
(`emp_clerk`, `emp_analyst` or `aud_reviewer`) and its password (`<your_password>`, the one you chose when you created the user) and click **Connect**.

## Live demonstration order

1. Connect as `emp_clerk`: the banner shows the user and the PDB name.
2. Dashboard tab: choose a year and show the charts.
3. Add or correct a record tab: on a weekday save a record; the database denies it (message shown in red). On a weekend or with the test date set by the administrator, the record is saved and an `import_id` is shown.
4. Disconnect, connect as `aud_reviewer`, open the Audit log tab: the DENIED row of the attempt is there with the user name.
5. Connect as `emp_analyst`: the Add tab says the account cannot enter data, and the audit tab says the account cannot read the log.

## Screenshots (in `innovation/screenshots/`)

| File | What it shows |
|---|---|
| `I1_connected.png` | Banner with user, PDB name and rule status |
| `I2_dashboard.png` | Dashboard charts |
| `I3_record_saved.png` | A record saved on an allowed day (new import_id) |
| `I4_record_denied.png` | The weekday or holiday message shown by the app |
| `I5_audit_log.png` | The DENIED attempt in the audit tab (auditor account) |
| `I6_access_blocked.png` | An account without the right is blocked |
| `I7_sql_proof.png` | The same record or audit row seen in SQL*Plus with the PDB name |
