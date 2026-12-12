# Phase V: PL/SQL Development

**Student:** Kanyere Kambasu Naomie | **ID:** 29298 | **Group:** c | **Project:** importcost
**PDB:** c_29298_naomie_importcost_db | **Course:** INSY 8311, Database Development with PL/SQL

The business logic works on the seven Phase IV tables: `classification`, `reporting_period`, `partner`, `hs_chapter`,
`hs_chapter_description`, `estimation_flag` and `import_record` (Rwanda imports from UN Comtrade, 2021 to 2025).

## Inventory of the code

| Type | Name | Parameters | Purpose |
|---|---|---|---|
| Function | `fn_is_valid_chapter` | IN chapter code | Validation: is the HS chapter well formed and known (returns Y or N) |
| Function | `fn_get_chapter_description` | IN chapter, IN year | Lookup: chapter wording for the HS version of that year |
| Function | `fn_get_partner_total` | IN partner, IN year | Calculation: total value imported from a partner in a year |
| Function | `fn_get_world_share` | IN partner, IN year | Calculation: share of the world total, in percent |
| Procedure | `prc_add_partner` | all IN | Adds a partner (country or aggregate) |
| Procedure | `prc_add_import_record` | IN year, partner, chapter, value, flag; OUT new id | Adds one import record |
| Procedure | `prc_update_import_value` | IN id; IN OUT value (new value in, old value out) | Corrects the value of a record |
| Procedure | `prc_remove_import_record` | IN id; OUT removed value | Removes a record (world totals are protected) |
| Package | `pkg_import_admin` | see below | Public: `prc_adjust_partner_year`, `prc_add_partner_with_record`, `fn_get_growth_rate`. Private: `prc_check_percent`, `fn_partner_year_has_records` |
| Cursor | `cur_records` (in the package) | explicit cursor, `BULK COLLECT ... LIMIT`, `FORALL` | Bulk correction of all records of a partner in a year |
| Analytics | `plsql/analytics/01` to `05` | RANK, LAG, running total, NTILE, ROW_NUMBER | Business questions on the data |

## Design questions

### 1. Which business problem does each procedure and function solve, and why should the logic live in the database?

- `fn_is_valid_chapter` stops records with a wrong product code from entering the data.
- `fn_get_chapter_description` gives the right product name for a year, because five chapters (15, 16, 24, 84, 88) are worded differently in HS version H4 (2021, 2022) and H6 (2023 to 2025).
- `fn_get_partner_total` and `fn_get_world_share` answer "how much do we import from this partner, and how important is it?" in one call.
- `prc_add_partner`, `prc_add_import_record`, `prc_update_import_value` and `prc_remove_import_record` are the only controlled ways to add, correct or delete data. They apply the business rules (no negative value, no unknown chapter, world totals protected).
- `pkg_import_admin.prc_adjust_partner_year` applies a statistical revision to a whole partner-year at once.
- `pkg_import_admin.prc_add_partner_with_record` creates a new supplier and its first record as one unit.
- `pkg_import_admin.fn_get_growth_rate` gives the yearly growth of a partner.

The logic lives in the database because every application (an APEX page, a script, a report) then follows the same rules, the data does not travel to the application for every calculation, and the rules are enforced even when someone uses SQL directly.

### 2. How will the code keep working if the data type or size of a column changes?

Every parameter, variable and return type is anchored with `%TYPE` (for example `import_record.cif_value_usd%TYPE`), so it follows the column automatically. No size or precision is written in the code. Collections use `%TYPE` elements. If a column is changed, the dependent objects become invalid and recompile automatically at the next call.

### 3. Which values might change in the future, and how are they kept out of the code?

- The largest allowed correction (100 percent) and the batch size (500 rows) are constants in the package specification (`c_max_percent`, `c_batch_size`).
- The world total is found through the `is_aggregate = 'Y'` column of `partner`, not through a fixed partner code such as 0.
- The description of a chapter is found through the HS version stored in `reporting_period`, not through fixed codes such as H4 or H6.
- Error numbers and messages are written once, in the exception section of each subprogram.

### 4. Which Oracle errors can each subprogram raise, and how are they turned into clear messages?

| Subprogram | Oracle error | Message number |
|---|---|---|
| `fn_is_valid_chapter` | VALUE_ERROR (returns N), any unexpected error | ORA-20010 |
| `fn_get_chapter_description` | NO_DATA_FOUND, TOO_MANY_ROWS | ORA-20011 |
| `fn_get_partner_total` | user-defined `e_partner_not_found` | ORA-20012 |
| `fn_get_world_share` | ZERO_DIVIDE (no world total) | ORA-20013 |
| `prc_add_partner` | user-defined `e_missing_value`, DUP_VAL_ON_INDEX (ORA-00001), check violation (ORA-02290) | ORA-20020, 20021, 20022 |
| `prc_add_import_record` | user-defined `e_invalid_value` and `e_invalid_chapter`, DUP_VAL_ON_INDEX, parent key missing (ORA-02291) | ORA-20030, 20033, 20031, 20032 |
| `prc_update_import_value` | user-defined `e_invalid_value`, NO_DATA_FOUND | ORA-20040, 20041 |
| `prc_remove_import_record` | NO_DATA_FOUND, user-defined `e_aggregate_protected` | ORA-20051, 20052 |
| `prc_adjust_partner_year` | `e_invalid_percent`, `e_no_records`, value too large (ORA-01438, VALUE_ERROR) | ORA-20061, 20062, 20063 |
| `fn_get_growth_rate` | NO_DATA_FOUND | ORA-20064 |
| every subprogram | any other error | ORA-20099 with the original message |

Every handler uses `RAISE_APPLICATION_ERROR` with a sentence a user can understand. An error that already has a number between ORA-20000 and ORA-20999 is passed on unchanged, so a clear message is never replaced by a generic one.

### 5. Where should each COMMIT happen?

No subprogram commits. The program that calls them decides when a unit of work is complete, so that several calls (for example adding a partner, then its records) can succeed or fail together. The subprograms that change several rows use a SAVEPOINT and `ROLLBACK TO` that savepoint on failure, which leaves the caller's earlier work untouched. The only COMMIT in the project code is inside `prc_log_test` (an autonomous transaction used by the tests), so that the test log survives the ROLLBACK of the test data.

### 6. What does each window-function result tell us, and what decision follows?

| Analysis | Result | Decision |
|---|---|---|
| 01 `RANK()` | Order of the partners by yearly total | Which suppliers deserve long-term contracts |
| 02 `LAG()` | Growth or fall compared with the previous year | Detect a falling supplier (risk) or a fast-growing dependency |
| 03 running total (`SUM() OVER`) | Cumulative share of the world imports by chapter | Concentrate monitoring on the few chapters that make 80 percent |
| 04 `NTILE(4)` | Quartile of each chapter | Strategic chapters (quartile 1) against chapters to review less often |
| 05 `ROW_NUMBER()` | The top three chapters of each partner | Know what each supplier is relied on for and where to find alternatives |

### 7. How do we prove that every object compiled?

Each script ends with `SHOW ERRORS`. The script `tests/12_compile_check.sql` lists every function, procedure, package and package body from `USER_OBJECTS` with its status (all must be `VALID`), counts the invalid objects (must be 0) and shows `USER_ERRORS` (must be empty). The screenshot of that output is stored in `screenshots/`.

### 8. Naming convention

| Object | Convention | Example |
|---|---|---|
| Procedure | `prc_` + verb + object | `prc_add_partner` |
| Function | `fn_` + verb + object | `fn_get_world_share` |
| Package | `pkg_` + topic | `pkg_import_admin` |
| Parameter | `p_` | `p_period_year` |
| Local variable | `v_` | `v_total` |
| Constant | `c_` | `c_max_percent` |
| Cursor | `cur_` | `cur_records` |
| Exception | `e_` | `e_invalid_percent` |
| Collection type | `t_` | `t_id_tab` |

A convention matters because the reader can tell at once what kind of object a name is (a parameter, a variable or a column), names never clash with column names inside SQL statements, and the code is easier to review and to maintain.

## Transactions and bulk processing

- **Bulk processing:** `prc_adjust_partner_year` opens the explicit cursor `cur_records` (with `FOR UPDATE`), reads rows with `BULK COLLECT ... LIMIT c_batch_size`, and updates them with one `FORALL` per batch. This is faster than one UPDATE per row because the PL/SQL and SQL engines are switched once per batch instead of once per row.
- **One unit of work:** `prc_add_partner_with_record` sets a SAVEPOINT, adds the partner and its first record, and rolls back to the SAVEPOINT if either step fails.

## Testing

The script `tests/11_plsql_tests.sql` tests every function, procedure and package subprogram with normal inputs, edge cases (boundaries of the rules) and invalid inputs. Each test writes a row in `TEST_LOG` with the description, the expected result, the actual result and PASS or FAIL, so a reader can compare them. The last test proves that a unit of work that fails part-way leaves the number of partners, the number of records and the total value unchanged. The recorded results are in `tests/` and the screenshots are in `screenshots/`.
