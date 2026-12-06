# Dataset Card: Rwanda Imports by HS Chapter and Partner (UN Comtrade)

## 1. Description

| Item | Value |
|---|---|
| Raw file | `data/raw/UNComtrade-trade-statistics-official-CAHS-20261206-1852.csv` (never edited) |
| Source | UN Comtrade database, United Nations Statistics Division |
| Source link | https://comtradeplus.un.org |
| Query used | Goods, annual, HS classification, reporter Rwanda (646), flow Import, commodity = all HS 2-digit chapters, partners = World plus 7 countries, second partner = World, mode of transport = total, customs procedure = total, years 2021 to 2025 |
| Partners in the file | World, China, Democratic Republic of the Congo, Kenya, United Arab Emirates, Uganda, United Republic of Tanzania, USA |
| Format | CSV, comma separated, header row, UTF-8 with byte order mark (BOM) |
| Size | 3,375 records, 47 columns, 952,548 bytes |
| Date collected | 2026-12-06 |
| SHA-256 of the raw file | `991d3e13459f9a23f9c9b34d55a41e663d68cde1c39c6024b486d6314262a573` |
| Personal data | None. The records are national trade statistics, not data about people. |

**What one record represents:** the value of Rwanda's imports in one year, of one HS chapter (2-digit product group), coming from one partner (a country, or the world total), valued at CIF in US dollars.

## 2. Licence and use

- UN Comtrade data is free to access, but it is **not published under an open licence**. Use is governed by the UN Comtrade usage agreement (https://comtradeplus.un.org/license-agreement), which states that the content is copyrighted and restricts copying, redistribution, publication and commercial exploitation without permission from the United Nations.
- This dataset is used here only for academic coursework, with the source cited.
- Because the agreement restricts redistribution, keep the GitHub repository private with the instructor added as a collaborator, or confirm with the instructor that a public repository is acceptable.

## 3. Data quality report (counts only, nothing fixed yet)

All figures come from the raw file as downloaded. Cleaning is planned for Phase IV.

| # | Check | Result |
|---|---|---|
| 1 | Records | 3,375 (475 for "World", 2,900 for the 7 countries) |
| 2 | Fully duplicated rows | 0 |
| 3 | Duplicate natural keys (year, partner, HS chapter) | 0 |
| 4 | Columns holding a single constant value | 32 of 47 |
| 5 | `fobvalue` missing | 2,682 rows (79.5%); present only for 2022 (693 rows) |
| 6 | `qtyUnitAbbr` and `altQtyUnitAbbr` missing | 3,375 rows each (100%) |
| 7 | `qty` equal to 0 | 3,375 rows (100%) |
| 8 | `netWgt` missing | 5 rows |
| 9 | `netWgt` equal to 0 | 3,370 rows (so no usable weight in any row) |
| 10 | Rows flagged as estimated (`legacyEstimationFlag = 4`) | 294 rows (8.7%) |
| 11 | HS chapter code stored as a number, leading zero lost (1 to 9 instead of 01 to 09) | 306 rows, 9 distinct chapters |
| 12 | HS chapters present | 95 of 99 (missing: 77, 93, 98, 99) |
| 13 | Missing combinations (year x partner x chapter) | 425 of 3,800 possible |
| 14 | Chapters with 2 different descriptions in `cmdDesc` | 5 chapters (15, 16, 24, 84, 88), affecting 179 rows |
| 15 | HS classification versions mixed | H4 in 1,310 rows (2021, 2022) and H6 in 2,065 rows (2023 to 2025) |
| 16 | "World" total rows mixed with country rows | 475 rows (risk of double counting when summing) |
| 17 | Non-standard ISO code for the world total (`W00`) | 475 rows |
| 18 | Very small CIF values | 117 rows below USD 100; 356 rows below USD 1,000 (minimum 0.787) |
| 19 | Period stored as a number (`refPeriodId` = 20210101 style) | 3,375 rows |
| 20 | Boolean columns stored as text `True`/`False` | 8 columns |
| 21 | `primaryValue` identical to `cifvalue` (duplicate information) | 3,375 rows |
| 22 | Long descriptions with semicolons in `cmdDesc` | 2,083 rows contain a semicolon; longest is 233 characters |

## 4. Columns that carry information

`refPeriodId`, `refYear`, `period`, `partnerCode`, `partnerISO`, `partnerDesc`, `classificationCode`, `cmdCode`, `cmdDesc`, `netWgt`, `isNetWgtEstimated`, `cifvalue`, `fobvalue`, `primaryValue`, `legacyEstimationFlag`. The other 32 columns are constant and will be dropped or turned into small reference values (see the field mapping in Phase II).
