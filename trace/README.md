# SQL Trace and TKPROF (Phase VI)

**Student:** Kanyere Kambasu Naomie | **ID:** 29298 | **Group:** c | **Project:** importcost

Two different transactions were traced with `DBMS_SESSION.SESSION_TRACE_ENABLE` (script `tests`-style run from
`trace/15_trace_transactions.sql`) and formatted with TKPROF:

| File | Transaction |
|---|---|
| `tkprof_T1_bulk.txt` | One bulk correction: explicit cursor, `BULK COLLECT ... LIMIT` and `FORALL` (`pkg_import_admin.prc_adjust_partner_year`) |
| `tkprof_T2_rows.txt` | The same correction done row by row in a loop (one UPDATE per row) |

Both change the 2025 imports of China by +5 percent and are rolled back, so the data is unchanged.

TKPROF command used (replace the trace file path with the one printed by the script):

```
tkprof <trace_file>.trc tkprof_T1_bulk.txt sys=no sort=exeela waits=yes
tkprof <trace_file>.trc tkprof_T2_rows.txt sys=no sort=exeela waits=yes
```

The comparison and the conclusions are in `docs/phase6_report.pdf` (question 4).
