# ============================================================
# Capstone Project: Cross-Border Trade and Import Cost Intelligence System
# Student name : Kanyere Kambasu Naomie
# Student ID   : 29298
# Group        : c
# Project name : importcost
# PDB          : c_29298_naomie_importcost_db
# Course       : INSY 8311, Database Development with PL/SQL
# ============================================================
# Innovation (option: user interface): a Streamlit web app connected to the Oracle PDB.
# - The app only SHOWS data (views) and CALLS the PL/SQL procedures and functions of Phases V and VI.
# - Every business rule stays in the database: the weekday / holiday trigger still denies a change made
#   through this app, and the audit log still records it.
# - No password or secret is stored in the code: the user types them in the sidebar at run time.
# - Administrator accounts are refused: the app works with least-privilege accounts (for example EMP_CLERK).

import oracledb
import pandas as pd
import streamlit as st

SCHEMA = "naomie_admin"                      # owner of the objects (the app never connects as this user)
BLOCKED_USERS = {"sys", "system", "naomie_admin", "pdbadmin"}

st.set_page_config(page_title="Import Cost Intelligence", layout="wide")


# ---------- helpers ----------
def get_conn():
    return st.session_state.get("conn")


def first_line(exc):
    """The first line of an Oracle error is the message meant for the user."""
    return str(exc).strip().splitlines()[0]


def run_query(sql, params=None):
    with get_conn().cursor() as cur:
        cur.execute(sql, params or {})
        columns = [c[0].lower() for c in cur.description]
        return pd.DataFrame(cur.fetchall(), columns=columns)


def safe_query(sql, params=None):
    """Runs a query; returns (DataFrame or None, error message or None)."""
    try:
        return run_query(sql, params), None
    except oracledb.DatabaseError as exc:
        get_conn().rollback()
        return None, first_line(exc)


def connect(user, password, host, port, service):
    if user.strip().lower() in BLOCKED_USERS:
        raise ValueError("Please use an application account (for example emp_clerk), not an administrator account.")
    return oracledb.connect(user=user.strip(), password=password, dsn=f"{host}:{port}/{service}")


# ---------- sidebar: connection ----------
with st.sidebar:
    st.header("Connection to the PDB")
    host = st.text_input("Host", "localhost")
    port = st.text_input("Port", "1521")
    service = st.text_input("Service name (PDB)", "c_29298_naomie_importcost_db")
    user = st.text_input("User")
    password = st.text_input("Password", type="password")
    if st.button("Connect"):
        try:
            st.session_state["conn"] = connect(user, password, host, port, service)
            st.session_state["user"] = user.strip().upper()
            st.success("Connected")
        except (ValueError, oracledb.DatabaseError) as exc:
            st.error(first_line(exc))
    if get_conn() is not None and st.button("Disconnect"):
        get_conn().close()
        st.session_state.pop("conn", None)
        st.rerun()

st.title("Rwanda Import Cost Intelligence")
st.caption("Cross-Border Trade and Import Cost Intelligence System | Kanyere Kambasu Naomie | ID 29298")

if get_conn() is None:
    st.info("Connect with an application account in the sidebar (password typed at run time, never stored).")
    st.stop()

# ---------- status banner: who, which PDB, which rule status ----------
who, _ = safe_query("SELECT SYS_CONTEXT('USERENV','SESSION_USER') AS db_user, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual")
c1, c2, c3 = st.columns(3)
if who is not None:
    c1.metric("Connected as", who.iloc[0]["db_user"])
    c2.metric("PDB", who.iloc[0]["pdb"])
status, _ = safe_query(f"SELECT {SCHEMA}.fn_check_restriction AS status, {SCHEMA}.fn_is_test_mode AS test_mode FROM dual")
if status is not None:
    rule = status.iloc[0]["status"]
    c3.metric("Rule status today", rule + (" (test date)" if status.iloc[0]["test_mode"] == "Y" else ""))
    if rule != "NONE":
        st.warning("Today is a weekday or a public holiday: the database will DENY every INSERT, UPDATE and DELETE.")

tab_dash, tab_add, tab_figures, tab_audit = st.tabs(["Dashboard", "Add or correct a record", "Partner figures", "Audit log"])

# ---------- tab 1: dashboard (reads the views) ----------
with tab_dash:
    years_df, err = safe_query(f"SELECT DISTINCT period_year FROM {SCHEMA}.vw_partner_year_total ORDER BY period_year")
    if err:
        st.error(err)
    else:
        year = st.selectbox("Year", years_df["period_year"].tolist(), index=len(years_df) - 1, key="dash_year")
        totals, err = safe_query(
            f"SELECT partner_name, total_cif_usd FROM {SCHEMA}.vw_partner_year_total WHERE period_year = :y ORDER BY total_cif_usd DESC",
            {"y": year})
        if err:
            st.error(err)
        else:
            left, right = st.columns(2)
            left.subheader(f"Imports by partner country in {year} (USD)")
            left.bar_chart(totals.set_index("partner_name")["total_cif_usd"])
            trend, _ = safe_query(f"SELECT period_year, partner_name, total_cif_usd FROM {SCHEMA}.vw_partner_year_total")
            if trend is not None:
                right.subheader("Trend by year (USD)")
                right.line_chart(trend.pivot(index="period_year", columns="partner_name", values="total_cif_usd"))
        top, err = safe_query(
            f"SELECT chapter_code, SUBSTR(chapter_description, 1, 60) AS description, cif_value_usd "
            f"FROM {SCHEMA}.vw_import_report WHERE period_year = :y AND is_aggregate = 'Y' "
            f"ORDER BY cif_value_usd DESC FETCH FIRST 10 ROWS ONLY", {"y": year})
        st.subheader(f"Ten largest product chapters in {year} (world total)")
        if err:
            st.info(f"Not available for this account: {err}")
        else:
            st.dataframe(top, use_container_width=True, hide_index=True)

# ---------- tab 2: add or correct a record (calls the procedures) ----------
with tab_add:
    partners, err = safe_query(f"SELECT partner_code, partner_name FROM {SCHEMA}.partner WHERE is_aggregate = 'N' ORDER BY partner_name")
    chapters, err2 = safe_query(f"SELECT chapter_code FROM {SCHEMA}.hs_chapter ORDER BY chapter_code")
    years2, err3 = safe_query(f"SELECT period_year FROM {SCHEMA}.reporting_period ORDER BY period_year")
    if err or err2 or err3:
        st.info(f"This account cannot enter data: {err or err2 or err3}")
    else:
        st.subheader("Add an import record (calls prc_add_import_record)")
        names = dict(zip(partners["partner_name"], partners["partner_code"]))
        a1, a2, a3, a4 = st.columns(4)
        p_name = a1.selectbox("Partner", list(names.keys()), key="add_partner")
        p_year = a2.selectbox("Year", years2["period_year"].tolist(), key="add_year")
        p_chapter = a3.selectbox("HS chapter", chapters["chapter_code"].tolist(), key="add_chapter")
        p_value = a4.number_input("CIF value (USD)", min_value=0.0, step=100.0, format="%.3f", key="add_value")
        if st.button("Save record"):
            conn = get_conn()
            try:
                with conn.cursor() as cur:
                    new_id = cur.var(int)
                    cur.execute(f"BEGIN {SCHEMA}.prc_add_import_record(:y, :p, :c, :v, :f, :id); END;",
                                {"y": int(p_year), "p": int(names[p_name]), "c": p_chapter, "v": p_value, "f": 0, "id": new_id})
                conn.commit()
                st.success(f"Record saved with import_id {new_id.getvalue()}")
            except oracledb.DatabaseError as exc:
                conn.rollback()
                st.error(first_line(exc))

        st.subheader("Correct a value (calls prc_update_import_value)")
        u1, u2 = st.columns(2)
        up_name = u1.selectbox("Partner", list(names.keys()), key="upd_partner")
        up_year = u2.selectbox("Year", years2["period_year"].tolist(), key="upd_year")
        recs, err = safe_query(
            f"SELECT import_id, chapter_code, cif_value_usd FROM {SCHEMA}.import_record "
            f"WHERE partner_code = :p AND period_year = :y ORDER BY chapter_code", {"p": int(names[up_name]), "y": int(up_year)})
        if err:
            st.error(err)
        elif recs.empty:
            st.info("No record for this partner and year.")
        else:
            st.dataframe(recs, use_container_width=True, hide_index=True)
            r1, r2 = st.columns(2)
            rec_id = r1.selectbox("import_id", recs["import_id"].tolist(), key="upd_id")
            new_value = r2.number_input("New CIF value (USD)", min_value=0.0, step=100.0, format="%.3f", key="upd_value")
            if st.button("Update value"):
                conn = get_conn()
                try:
                    with conn.cursor() as cur:
                        v = cur.var(oracledb.DB_TYPE_NUMBER)
                        v.setvalue(0, new_value)
                        cur.execute(f"BEGIN {SCHEMA}.prc_update_import_value(:id, :v); END;", {"id": int(rec_id), "v": v})
                        old_value = v.getvalue()
                    conn.commit()
                    st.success(f"Value updated. The old value was {old_value}")
                except oracledb.DatabaseError as exc:
                    conn.rollback()
                    st.error(first_line(exc))

# ---------- tab 3: partner figures (calls the functions) ----------
with tab_figures:
    allp, err = safe_query(f"SELECT partner_code, partner_name FROM {SCHEMA}.partner ORDER BY partner_name")
    if err:
        st.info(f"Not available for this account: {err}")
    else:
        pn = dict(zip(allp["partner_name"], allp["partner_code"]))
        f1, f2 = st.columns(2)
        fp = f1.selectbox("Partner", list(pn.keys()), key="fig_partner")
        fy = f2.selectbox("Year", [2021, 2022, 2023, 2024, 2025], index=4, key="fig_year")
        params = {"p": int(pn[fp]), "y": int(fy)}
        m1, m2, m3 = st.columns(3)
        total, err = safe_query(f"SELECT {SCHEMA}.fn_get_partner_total(:p, :y) AS v FROM dual", params)
        share, err2 = safe_query(f"SELECT {SCHEMA}.fn_get_world_share(:p, :y) AS v FROM dual", params)
        growth, err3 = safe_query(f"SELECT {SCHEMA}.pkg_import_admin.fn_get_growth_rate(:p, :y) AS v FROM dual", params)
        m1.metric("Total imported (USD)", f"{total.iloc[0]['v']:,.0f}" if total is not None else "n/a")
        m2.metric("Share of the world total (%)", f"{share.iloc[0]['v']}" if share is not None else "n/a")
        g = growth.iloc[0]["v"] if growth is not None else None
        m3.metric("Growth vs previous year (%)", "n/a" if g is None or pd.isna(g) else f"{g}")
        for message in (err, err2, err3):
            if message:
                st.caption(f"Not available for this account: {message}")

# ---------- tab 4: audit log (security monitoring) ----------
with tab_audit:
    audit, err = safe_query(
        f"SELECT audit_id, db_user, TO_CHAR(action_time, 'YYYY-MM-DD HH24:MI:SS') AS action_time, "
        f"TO_CHAR(check_date, 'YYYY-MM-DD') AS check_date, test_mode, table_name, operation, result, reason, rows_affected "
        f"FROM {SCHEMA}.audit_log ORDER BY audit_id DESC FETCH FIRST 200 ROWS ONLY")
    if err:
        st.warning(f"This account cannot read the audit log ({err}). Connect as the auditor account to see it.")
    else:
        counts = audit.groupby(["db_user", "result"]).size().unstack(fill_value=0)
        st.subheader("Attempts per user")
        st.bar_chart(counts)
        st.subheader("Last attempts (denied attempts are kept too)")
        st.dataframe(audit, use_container_width=True, hide_index=True)
