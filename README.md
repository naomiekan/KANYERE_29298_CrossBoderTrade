# Cross-Border Trade and Import Cost Intelligence System

| | |
|---|---|
| **Student** | Kanyere Kambasu Naomie |
| **Student ID** | 29298 |
| **Group** | c |
| **Course** | INSY 8311, Database Development with PL/SQL (Instructor: Eric Maniraguha) |
| **PDB name** | `c_29298_naomie_importcost_db` (Oracle Database 21c Enterprise Edition) |
| **Admin user** | `naomie_admin` (DBA role inside the PDB) |
| **Repository** | `naomie_29298_importcost` |

## 1. Problem and objectives

**Problem.** Importers in Rwanda, especially small and medium businesses, often choose suppliers using only the invoice price. The real cost of an import (the landed cost) also includes freight, customs duty, VAT, excise, clearing fees and exchange rate changes. These rules are published in different places and are usually applied by hand. Research shows that exemptions make the duties actually collected much lower than the statutory rates (Edwards et al., 2025; de Melo & Regolo, 2014), and existing tools give one-off estimates with no history. As a result, importers misjudge costs and lose margin.

**Main objective.** Build an Oracle PL/SQL database that calculates and stores the total landed cost of goods imported into Rwanda.

**Specific objectives.**
1. Model the import process in 3NF tables.
2. Load real trade data and prepare the tariff and exchange rate reference data.
3. Automate calculations and checks in PL/SQL (procedures, functions, package).
4. Enforce business rules and audit every change with triggers and an audit log.
5. Provide an interactive layer (a web app) that calls the PL/SQL code.

## 2. Data source

- **Dataset:** UN Comtrade, Rwanda imports by HS chapter (95 product groups), partner (7 countries and the world total) and year (2021 to 2025). Link: https://comtradeplus.un.org
- **Size:** 3,375 records, 47 columns, one CSV file stored unchanged in `data/raw/`.
- **Licence:** UN Comtrade usage agreement (free access; copying, redistribution and publication are restricted without permission from the United Nations). Used here for academic coursework only, with the source cited.
- **Personal data:** none (national trade statistics).
- **Dataset card with 22 data quality counts:** [data/dataset_card.md](data/dataset_card.md)

## 3. Business process (Phase I)

- **Process:** recording an import shipment and calculating its landed cost.
- **Modeling tool:** diagrams.net (draw.io)
- **Published diagram link:** `<https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=classic&highlight=0000ff&edit=_blank&layers=1&nav=1&title=BPMN_Phase1_diagram.drawio&dark=auto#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>
- **Explanation and analysis:** [docs/business_process/](docs/business_process/)

## 4. Database design (Phases II to IV)

- **ERD (crow's foot):** ![ERD](docs/design/erd.png)
- **Data dictionary:** [docs/design/data_dictionary.md](docs/design/data_dictionary.md)
- **Normalization (UNF to 3NF with real rows and the field mapping):** [docs/design/normalization.md](docs/design/normalization.md)
- **Seven tables in 3NF:** `classification`, `reporting_period`, `partner`, `hs_chapter`, `hs_chapter_description`, `estimation_flag`, `import_record` (3,375 rows), plus `holidays`, `rule_clock` and `audit_log` (Phase VI).
- **Constraints:** primary key, foreign key, unique, check, not null and default, all named, all ENABLED and VALIDATED. Delete rules: CASCADE (chapter descriptions), SET NULL (estimation flag), NO ACTION (trade history).
- **Indexes:** every foreign key is indexed, plus a composite and a function-based index, stored in `importcost_idx`.
- **Views:** `vw_import_report`, `vw_partner_year_total`, `vw_world_total_by_chapter` (WITH READ ONLY), `vw_country_partner` (WITH CHECK OPTION).

## 5. How to run (in order)

Use SQL*Plus. Passwords are never stored in the scripts: each script asks for them with a hidden prompt (`ACCEPT ... HIDE`). Edit the variable block at the top of the Phase III scripts first (names and file paths of your installation).

| Step | Scripts | Run as | What it does |
|---|---|---|---|
| 1 | `database/setup/01_create_pdb.sql` to `05_verify.sql` (and `06_em_express.sql`) | SYSDBA, then the PDB admin | Creates the PDB, the admin user, the tablespaces, shows the archive log mode and verifies everything |
| 2 | `database/ddl/01_create_tables.sql`, `02_constraints.sql`, `03_indexes.sql`, `04_views.sql` | `naomie_admin` | Creates the seven tables, constraints, indexes and views |
| 3 | Copy the raw CSV into the folder named in `database/dml/05_staging_load.sql`, then run `05_staging_load.sql`, `06_clean.sql`, `07_load_tables.sql` | `naomie_admin` | Loads the CSV with an external table, cleans it, fills the tables |
| 4 | `database/tests/08_constraint_tests.sql`, `09_cascade_tests.sql`, `10_validation.sql`; `queries/01_joins.sql` to `05_index_plan.sql` | `naomie_admin` | Proves the constraints and delete rules, validates the data, runs the test queries |
| 5 | `plsql/functions/01` to `04`, `plsql/procedures/05` to `08`, `plsql/packages/09`, `10`; `plsql/analytics/01` to `05`; `tests/11_plsql_tests.sql`, `tests/12_compile_check.sql` | `naomie_admin` | Creates the business logic, runs the window-function analyses and the recorded tests |
| 6 | `database/ddl/05_phase6_tables.sql`, `plsql/triggers/01` to `05`, `plsql/packages/11`, `12`, `database/security/01_roles_users_grants.sql`, `02_innovation_grants.sql` | `naomie_admin` | Creates the holiday, clock and audit tables, the rule and audit code, the 7 triggers, the roles and users |
| 7 | `tests/13_rule_tests.sql`, `tests/14_security_tests.sql`, `queries/06_audit_queries.sql`, `trace/15_trace_transactions.sql` | `naomie_admin` (the scripts reconnect as the other users) | Tests the weekday and holiday rule, access control, SQL injection, and traces two transactions for TKPROF |
| 8 | `innovation/README.md` | any application account | Starts the web app |

## 6. PL/SQL, triggers and security

- **Functions:** `fn_is_valid_chapter`, `fn_get_chapter_description`, `fn_get_partner_total`, `fn_get_world_share`.
- **Procedures:** `prc_add_partner`, `prc_add_import_record`, `prc_update_import_value` (IN OUT parameter), `prc_remove_import_record`.
- **Package `pkg_import_admin`:** `prc_adjust_partner_year` (explicit cursor, BULK COLLECT, FORALL, SAVEPOINT), `prc_add_partner_with_record` (one unit of work), `fn_get_growth_rate`; private subprograms `prc_check_percent` and `fn_partner_year_has_records`.
- **Window functions:** RANK, LAG, running total, NTILE, ROW_NUMBER (`plsql/analytics/`).
- **Design answers:** [plsql/README.md](plsql/README.md)
- **Mandatory rule:** no INSERT, UPDATE or DELETE on weekdays or public holidays (table `holidays`), enforced on all seven data tables by one compound trigger (`import_record`) and six simple triggers. Clear errors: ORA-20901 (weekday), ORA-20902 (holiday).
- **Audit log:** every attempt, allowed or denied, with the user, time, table, operation and result. It is written in an autonomous transaction, so denied attempts survive the rollback of the denied change.
- **Access control:** roles `role_employee`, `role_analyst`, `role_auditor`, with the users `emp_clerk`, `emp_analyst`, `aud_reviewer` (least privilege).
- **SQL injection:** bind variables everywhere; `pkg_secure_search` uses wildcard escaping, a white list and `DBMS_ASSERT`; an unsafe version was shown only to demonstrate the attack.
- **Test date:** the administrator can set a test date (`prc_set_test_date`) to test weekdays, weekends and holidays on any day; it is audited.
- **Phase VI report:** [docs/phase6_report.pdf](docs/phase6_report.pdf); **TKPROF output:** [trace/](trace/).

## 7. Innovation

- **Option:** user interface. A Streamlit web app connected to the PDB that shows dashboards, calls the PL/SQL procedures and functions, and shows the audit log.
- **Change from Phase 0:** I planned Oracle APEX and used Streamlit instead, because a Python app connects to the existing PDB with a normal driver and can be run and explained line by line. The option is the same.
- **Safety:** the app never changes data itself; the weekday trigger still denies a change made through the app. It refuses administrator accounts and never stores a password.
- **Folder:** [innovation/](innovation/) (README, source code, screenshots).

## 8. Data pipeline, challenges and future work

![Data pipeline](docs/pipeline/data_pipeline.png)

Raw CSV (UN Comtrade) -> quality check and 3NF design -> PDB and tablespaces -> external table, cleaning, loading -> PL/SQL logic -> triggers and audit log -> web app -> reports and dashboards.

**Challenges and how I solved them**
1. **The first dataset had no product detail.** My first download was only totals by partner (every product code was `TOTAL`). I changed the query to HS 2-digit chapters and obtained 3,375 records.
2. **Data quality problems.** FOB is empty or 0 in every row, weights are 0, the chapter code lost its leading zero (306 rows), the world total was mixed with countries (475 rows), and two HS versions use different wording for five chapters. I counted these in the dataset card, designed `hs_chapter_description` by HS version, padded the code, and flagged the aggregate partner with `is_aggregate`.
3. **Loading a CSV with commas inside quoted text.** I used an external table with `OPTIONALLY ENCLOSED BY '"'` and a text-only staging table.
4. **Testing a weekday rule on a weekend.** I added a one-row `rule_clock` table that only the administrator can change, and every audit row says if the date was simulated.
5. **Denied attempts disappearing with the rollback.** I wrote the audit row in an autonomous transaction.
6. **Passwords in scripts.** I replaced them with hidden prompts so that no secret is committed.

**Future work**
- Add the tariff rate, exchange rate and freight tables and a shipment table, so that the system calculates the true landed cost of each shipment, the original goal of the project.
- Let importers compare suppliers and forecast freight and currency trends with analytic SQL or machine learning.
- Keep the holiday table up to date from the official calendar, and add Oracle Unified Auditing and protection against DDL such as TRUNCATE.
- Add dashboards for managers (Power BI or APEX) on top of the same views.

## 9. Repository structure

```
naomie_29298_importcost/
├── README.md
├── data/               raw/ and dataset_card.md
├── docs/
│   ├── research/       research_log.md
│   ├── proposal/       proposal
│   ├── business_process/
│   ├── design/         normalization.md, erd.png, data_dictionary.md
│   ├── pipeline/       data_pipeline.png
│   ├── presentation/   final presentation (.pptx)
│   └── phase6_report.pdf
├── database/           setup/, ddl/, dml/, tests/, security/
├── plsql/              functions/, procedures/, packages/, analytics/, triggers/, README.md
├── queries/            test queries and audit log queries
├── tests/              PL/SQL, rule and security tests
├── trace/              SQL Trace script and TKPROF output
├── innovation/         README.md, app.py, requirements.txt, screenshots/
└── screenshots/        evidence showing the PDB name
```

## 10. References (APA)

de Melo, J., & Regolo, J. (2014). *Revenue and welfare implications for Rwanda and Uganda of finalizing an Economic Partnership Agreement with the EU* (Working paper). International Growth Centre. https://archive-ouverte.unige.ch/unige:47262

Easyship. (n.d.). *Rwanda import duty and taxes calculator*. https://www.easyship.com/duties-and-taxes-calculator/rwanda

Edwards, L., Chien, J., Kumwenda, M., Hakizimzna, N., & Rwagasana, C. S. (2025). *Quantifying the revenue implications of the AfCFTA for Rwanda* (Working paper RWA-25116). International Growth Centre. https://www.theigc.org/sites/default/files/2025-12/Edwards-Chien-Kumwenda-Hakizimzna-Rwagasana-Working-Paper-September-2025%20.pdf

Oracle. (2025). *Oracle Database PL/SQL language reference* (Release 23ai, F46753-09). Oracle Corporation. https://docs.oracle.com/cd/G11854_01/lnpls/database-pl-sql-language-reference.pdf

U.S. International Trade Administration. (n.d.). *Rwanda country commercial guide: Import tariffs*. https://www.trade.gov/country-commercial-guides/rwanda-import-tariffs

United Nations Statistics Division. (n.d.). *UN Comtrade database* [Data set]. https://comtradeplus.un.org

World Bank. (n.d.). *Rwanda trade summary* [Data set]. World Integrated Trade Solution. https://wits.worldbank.org/CountryProfile/en/RWA
