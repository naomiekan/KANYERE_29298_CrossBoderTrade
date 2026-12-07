# Cross-Border Trade and Import Cost Intelligence System

**Student:** Kanyere kambasu naomie 
**Student ID:** 29298
**Course:** INSY 8311 – Database Development with PL/SQL
**Instructor:** Eric Maniraguha
**Institution:** Adventist University of Central Africa (AUCA), Faculty of Information Technology
**Academic year:** 2026–2027, Semester I

---

## 1. Problem Statement

Importers in Rwanda, especially small and medium businesses, often decide what to buy from abroad using only the supplier's invoice price. The real cost of bringing goods into the country, known as the landed cost, also includes freight and insurance, customs duty, VAT, port and clearing fees, and exchange rate changes between the order date and the payment date. These costs are scattered across different sources (tariff schedules, bank exchange rates, freight quotes), are usually calculated by hand, and are often discovered only after the goods arrive. This leads to underpriced products, reduced margins, and poor sourcing decisions.

This project builds an Oracle database with PL/SQL that records shipments, applies tariff and exchange rate rules automatically, and reports the true cost and profitability of every import.

## 2. Objectives

**Main objective:** Design and implement an Oracle PL/SQL database system that calculates, stores, and analyses the total landed cost of imported goods into Rwanda.

**Specific objectives:**
1. Model the import process (order, shipment, clearance, delivery) and store it in a normalized (3NF) database.
2. Load real trade, tariff, and exchange rate data into the database.
3. Implement PL/SQL procedures, functions, and packages that calculate duty, VAT, freight allocation, and total landed cost per shipment.
4. Enforce business rules and record every change with triggers and an audit log.
5. Provide an interactive layer that lets users record shipments and view cost reports.

## 3. Data Source

> Fill in the exact dataset(s) once you have downloaded and checked them.

| Data | Planned source | Use in the project |
|------|----------------|--------------------|
| Rwanda imports by HS code and partner country | UN Comtrade (https://comtradeplus.un.org/en/trade-statistics?type=C&freq=A&cl=HS&cmd=TOTAL&period=2025,2023,2021,2024,2022,2019,2018,2016,2014,2015,2010&reporter=646&partner=all&flow=M&partner2=0&mot=0&customs=C00&breakdown=plus&aggregate=NONE) and/or NISR foreign trade reports (https://statistics.gov.rw/statistical-publications/business-establishment-finance-trade/business-establishment-finance-trade/formal-external-trade-goods-august-2026) | Products, suppliers' countries, import values |
| Tariff rates | World Bank WITS (https://wits.worldbank.org) / EAC Common External Tariff | Duty rate per HS code |
| Exchange rates (RWF/USD/EUR) | National Bank of Rwanda (https://www.bnr.rw) | Currency conversion and FX history |


## 4. Innovation

**Option chosen:** User interface 
**Tool:POWER BI

A simple web application connected to the Oracle database where an importer enters a shipment (product, HS code, supplier country, value, freight) and the application calls the PL/SQL procedure that calculates the landed cost. The application also shows cost breakdown reports and a comparison between supplier countries. All business rules stay in PL/SQL; the application only displays and submits data.

## 5. Planned Tables (3NF)

| Table | Purpose |
|-------|---------|
| `COUNTRIES` | Origin and partner countries, trade agreement status |
| `HS_CODES` | Product classification codes and descriptions |
| `PRODUCTS` | Products linked to an HS code |
| `SUPPLIERS` | Foreign suppliers and their country |
| `IMPORTERS` | Importing businesses (business data only) |
| `TARIFF_RATES` | Duty, VAT, and excise rates per HS code with effective dates |
| `EXCHANGE_RATES` | Daily or monthly currency rates |
| `FREIGHT_RATES` | Freight cost by route and transport mode |
| `SHIPMENTS` | Shipment header: importer, supplier, dates, status |
| `SHIPMENT_ITEMS` | Products, quantities, and values in each shipment |
| `COST_BREAKDOWN` | Calculated cost components per shipment |
| `AUDIT_LOG` | Record of changes and denied actions |


## 6. Planned PL/SQL Features

| Feature | Planned use |
|---------|-------------|
| **Procedures** | `add_shipment`, `calculate_landed_cost`, `update_tariff_rate`, `close_shipment` |
| **Functions** | `get_duty_rate(hs_code, date)`, `convert_currency(amount, from, to, date)`, `get_total_cost(shipment_id)` |
| **Cursors** | Loop through shipment items to allocate freight and compute duty; build monthly cost reports |
| **Packages** | `PKG_IMPORT_COST` (calculation logic) and `PKG_REPORTS` (summaries and comparisons) |
| **Triggers** | Block a shipment with a missing or expired tariff rate; recalculate cost when a rate changes; write to `AUDIT_LOG` on every insert, update, and delete |
| **Restriction rule** | Block data changes on restricted days according to the course rule, and log denied attempts |
| **Exceptions** | Unknown HS code, missing exchange rate, invalid quantity or value, duplicate shipment |
| **Collections / bulk processing** | Process many shipment items at once with `BULK COLLECT` |

## 7. Repository Structure


├── README.md
├── data/                 # datasets (or samples)
├── docs/
│   ├── research/         # research_log.md
│   ├── proposal/         # 2-page proposal
│   └── presentation/     # slides
└── innovation/           # added later


## 8. References

1. Edwards, L., Chien, J., Kumwenda, M., Hakizimzna, N., & Rwagasana, C. S. (2025). *Quantifying the revenue implications of the AfCFTA for Rwanda* (Working paper RWA-25116). International Growth Centre. https://www.theigc.org/sites/default/files/2025-12/Edwards-Chien-Kumwenda-Hakizimzna-Rwagasana-Working-Paper-September-2025%20.pdf
2. de Melo, J., & Regolo, J. (2014). *Revenue and welfare implications for Rwanda and Uganda of finalizing an Economic Partnership Agreement with the EU* (Working paper). International Growth Centre. https://archive-ouverte.unige.ch/unige:47262
3. U.S. International Trade Administration. (n.d.). *Rwanda country commercial guide: Import tariffs*. https://www.trade.gov/country-commercial-guides/rwanda-import-tariffs
4. Easyship. (n.d.). *Rwanda import duty and taxes calculator*. https://www.easyship.com/duties-and-taxes-calculator/rwanda
5. World Bank. (n.d.). *Rwanda trade summary* [Data set]. World Integrated Trade Solution (WITS). https://wits.worldbank.org/CountryProfile/en/RWA
6. Oracle. (2025). *Oracle Database PL/SQL language reference* (Release 23ai, F46753-09). Oracle Corporation. https://docs.oracle.com/cd/G11854_01/lnpls/database-pl-sql-language-reference.pdf

Phase I – Business Process Modeling

Process: Recording an import shipment and calculating its landed cost.
Description: An importer records a shipment, the system validates the data, retrieves tariff and exchange rates, and calculates the estimated landed cost. After customs clearance, the actual duties are recorded and compared with the estimate.
Modeling tool used: diagrams.net (draw.io)
Published diagram link: [paste your published link here]
Explanation document: docs/business_process/business_process_explanation.pdf
Process analysis (actors and data activities): docs/business_process/process_analysis.md

Phase III – Database (PDB) Creation

Oracle version: Oracle Database 21c Enterprise Edition (local installation)
PDB name: c_29298_naomie_importcost_db (open, state saved)
Admin user: naomie_admin (DBA role inside the PDB; default tablespace importcost_data, temporary tablespace importcost_temp)
Tablespaces: importcost_data (100M, autoextend next 10M, max 1G), importcost_idx (50M, autoextend next 10M, max 500M), importcost_temp (50M, autoextend next 10M, max 500M)
EM Express: https://localhost:5598/em
Archive log mode: checked in script 04 (a CDB-level setting; the explanation is in the script)
Scripts: database/setup/ (01_create_pdb.sql to 05_verify.sql, plus 06_em_express.sql)
Evidence: screenshots/ (PDB open, admin connection, archive log mode, EM Express, verification queries)
