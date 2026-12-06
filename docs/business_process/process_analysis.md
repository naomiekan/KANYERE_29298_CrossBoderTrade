# Phase I – Process Analysis

**Process:** Recording an import shipment and calculating its landed cost

## 1. Process definition

- **Purpose:** to know the real total cost of an import (goods value, freight, duty, excise, VAT, fees and exchange rate effects) before and after clearance.
- **Objectives:** record every shipment, calculate cost automatically, compare estimated and actual cost.
- **Expected outcome:** a stored landed cost per shipment, with an audit trail and reports.
- **Problem addressed:** importers calculate costs by hand and discover them too late.
- **Importance:** better pricing, protected margins and safer sourcing decisions.

## 2. Actors and responsibilities

| Actor | Type | Responsibility |
|---|---|---|
| Importer | User | Orders goods, records the shipment, reviews and accepts the estimate |
| Customs agent | Partner/employee | Declares goods to customs, records actual duties, updates release status |
| System (APEX app + PL/SQL) | System | Validates data, calculates costs, compares estimate and actual, writes the audit log |
| Administrator | Employee | Maintains tariff and exchange rates, reads reports |
| Foreign supplier | External | Issues the invoice and ships the goods |
| Rwanda Revenue Authority (RRA) | External | Sets duties and taxes, releases the goods |
| National Bank of Rwanda | External | Source of exchange rates |

## 3. Data-generating activities (C = create, R = retrieve, U = update, D = delete/archive)

| Activity | Type | Tables | Information generated or used |
|---|---|---|---|
| Record the shipment | C | SHIPMENTS, SHIPMENT_ITEMS | Importer, supplier, products, quantities, values |
| Check the HS code | R | HS_CODES | Code and description |
| Retrieve duty, excise and VAT rates | R | TARIFF_RATES | Rates and effective dates |
| Update tariff rates | U | TARIFF_RATES | New rates and dates |
| Retrieve exchange rate | R | EXCHANGE_RATES | Rate and date |
| Add exchange rate | C | EXCHANGE_RATES | Rate and date |
| Calculate landed cost | C | COST_BREAKDOWN | Freight share, duty, excise, VAT, total |
| Modify the shipment | U | SHIPMENTS, SHIPMENT_ITEMS | Corrected values |
| Record actual duties | U | SHIPMENTS, COST_BREAKDOWN | Duties paid, declaration date, release status |
| Record estimated vs actual difference | U | COST_BREAKDOWN | Variance |
| View reports | R | Several tables | Totals by product, country and month |
| Cancel and archive | D (archive) | SHIPMENTS | Status set to archived |
| Log every change | C | AUDIT_LOG | User, action, date and time |
