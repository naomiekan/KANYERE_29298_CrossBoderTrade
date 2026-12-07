# Normalization: from the raw UN Comtrade file to 3NF

**Project:** Cross-Border Trade and Import Cost Intelligence System  
**Raw file:** `data/raw/UNComtrade-trade-statistics-official-CAHS-20261206-1852.csv` (3,375 records, 47 columns)  
**Row values below are copied from the raw file.** Long product descriptions are cut with `…` to fit the tables.

## 1. Dependencies found in the data

Every dependency below was tested on the full file, not assumed.

| # | Dependency | Evidence in the raw file |
|---|---|---|
| D1 | `refYear, partnerCode, cmdCode` identify one record | 3,375 records and 0 duplicate keys |
| D2 | `partnerCode` determines `partnerISO` and `partnerDesc` | 8 distinct partner codes, each with exactly 1 ISO code and 1 name |
| D3 | `refYear` determines `classificationCode` | 2021 and 2022 are always H4; 2023, 2024 and 2025 are always H6 |
| D4 | `classificationCode` and `cmdCode` together determine `cmdDesc` | 190 distinct (classification, chapter) pairs, each with exactly 1 description; 5 chapters (15, 16, 24, 84, 88) are worded differently in H4 and H6 |
| D5 | `legacyEstimationFlag` determines `isNetWgtEstimated` | flag 0 always goes with False (3,081 rows); flag 4 always goes with True (294 rows) |
| D6 | `primaryValue` equals `cifvalue` | identical in all 3,375 rows |

## 2. Entities identified

| Entity | Why it is a table of its own |
|---|---|
| CLASSIFICATION | The HS version (H4, H6) is a repeated value shared by many years and chapters. |
| REPORTING_PERIOD | A year has one start date and one classification, repeated in every record of that year. |
| PARTNER | A partner country (or the world total) is described once and used in many records. |
| HS_CHAPTER | A product chapter (01 to 97) is a repeated value used in many records. |
| HS_CHAPTER_DESCRIPTION | Junction table that resolves the many-to-many link between CLASSIFICATION and HS_CHAPTER; it holds the wording of each chapter in each version. |
| ESTIMATION_FLAG | The estimation code (0 or 4) and its meaning are repeated in thousands of records. |
| IMPORT_RECORD | The fact table. It is also a junction table: it resolves the many-to-many link between PARTNER and HS_CHAPTER for each period and holds the trade values. |

This gives **7 related tables**.

## 3. Step-by-step normalization

### 3.1 UNF (unnormalized form)

The raw record is one wide row of 47 columns. Five real rows (selected columns):

| refYear | partnerCode | partnerISO | partnerDesc | classificationCode | cmdCode | cmdDesc | cifvalue | fobvalue | legacyEstimationFlag | isNetWgtEstimated |
|---|---|---|---|---|---|---|---|---|---|---|
| 2021 | 156 | CHN | China | H4 | 84 | Nuclear reactors, boilers, machin… | 78,482,718.70 | NULL | 0 | False |
| 2023 | 156 | CHN | China | H6 | 84 | Machinery and mechanical applianc… | 164,610,413.40 | NULL | 0 | False |
| 2022 | 404 | KEN | Kenya | H4 | 87 | Vehicles; other than railway or t… | 697,964.28 | 0.00 | 0 | False |
| 2025 | 0 | W00 | World | H6 | 24 | Tobacco and manufactured tobacco… | 9,885,911.25 | NULL | 0 | False |
| 2024 | 800 | UGA | Uganda | H6 | 15 | Animal, vegetable or microbial fa… | 1,322,792.80 | NULL | 0 | False |


Problems visible in these rows:
- The partner name and ISO code are repeated in every record of that partner (361 to 475 times).
- The classification code repeats for every record of the same year.
- The chapter description repeats in every record of that chapter and changes between H4 and H6 (chapter 84 above).
- `isNetWgtEstimated` always follows `legacyEstimationFlag`.

### 3.2 1NF

**Rule:** every cell holds one value, there are no repeating groups, and each row is identified by a key.

- The file has no repeating group: each record is one partner, one chapter and one year, and every cell is atomic. The semicolons in `cmdDesc` are part of one official description, so they are kept as a single value.
- **Key chosen:** (`refYear`, `partnerCode`, `cmdCode`). It was checked on all 3,375 rows (D1).
- The 32 columns that hold one constant value in every row (for example `flowCode`, `customsCode`, `qty`) do not break 1NF, but they carry no information, so they are not carried forward (see the field mapping in section 4).
- `primaryValue` is dropped because it equals `cifvalue` (D6). `netWgt` and `fobvalue` are dropped because they hold no usable value (`netWgt` is 0 or missing in every row; `fobvalue` is missing in 2,682 rows and 0 in the other 693). `period` is dropped because it repeats `refYear`.

Result: one table with 11 columns (`refPeriodId` is kept but not shown here), the same five rows as in UNF:

| refYear | partnerCode | partnerISO | partnerDesc | classificationCode | cmdCode | cmdDesc | cifvalue | legacyEstimationFlag | isNetWgtEstimated |
|---|---|---|---|---|---|---|---|---|---|
| 2021 | 156 | CHN | China | H4 | 84 | Nuclear reactors, boilers, machin… | 78,482,718.70 | 0 | False |
| 2023 | 156 | CHN | China | H6 | 84 | Machinery and mechanical applianc… | 164,610,413.40 | 0 | False |
| 2022 | 404 | KEN | Kenya | H4 | 87 | Vehicles; other than railway or t… | 697,964.28 | 0 | False |
| 2025 | 0 | W00 | World | H6 | 24 | Tobacco and manufactured tobacco… | 9,885,911.25 | 0 | False |
| 2024 | 800 | UGA | Uganda | H6 | 15 | Animal, vegetable or microbial fa… | 1,322,792.80 | 0 | False |

### 3.3 2NF

**Rule:** no column may depend on only part of the composite key (`refYear`, `partnerCode`, `cmdCode`).

| Split | Partial dependency removed | New table |
|---|---|---|
| `partnerISO`, `partnerDesc` leave the record | They depend only on `partnerCode` (D2). | PARTNER |
| `classificationCode` leaves the record | It depends only on `refYear` (D3). | REPORTING_PERIOD |
| `cmdDesc` leaves the record | It depends only on (`refYear`, `cmdCode`), which is part of the key (D3 and D4). | HS_CHAPTER_YEAR (temporary) |

**PARTNER** (3 of 8 rows):

| partnerCode | partnerISO | partnerDesc |
|---|---|---|
| 0 | W00 | World |
| 156 | CHN | China |
| 180 | COD | Dem. Rep. of the Congo |


**REPORTING_PERIOD** (all 5 rows):

| refYear | classificationCode |
|---|---|
| 2021 | H4 |
| 2022 | H4 |
| 2023 | H6 |
| 2024 | H6 |
| 2025 | H6 |


**HS_CHAPTER_YEAR** (temporary, 475 rows; 4 shown):

| refYear | cmdCode | cmdDesc |
|---|---|---|
| 2021 | 84 | Nuclear reactors, boilers, machin… |
| 2022 | 84 | Nuclear reactors, boilers, machin… |
| 2023 | 84 | Machinery and mechanical applianc… |
| 2022 | 87 | Vehicles; other than railway or t… |


**IMPORT_RECORD after 2NF** (same five rows):

| refYear | partnerCode | cmdCode | cifvalue | legacyEstimationFlag | isNetWgtEstimated |
|---|---|---|---|---|---|
| 2021 | 156 | 84 | 78,482,718.70 | 0 | False |
| 2023 | 156 | 84 | 164,610,413.40 | 0 | False |
| 2022 | 404 | 87 | 697,964.28 | 0 | False |
| 2025 | 0 | 24 | 9,885,911.25 | 0 | False |
| 2024 | 800 | 15 | 1,322,792.80 | 0 | False |


### 3.4 3NF

**Rule:** no non-key column may depend on another non-key column (no transitive dependency).

| Split | Transitive dependency removed | New table |
|---|---|---|
| `isNetWgtEstimated` leaves the record | `refYear, partnerCode, cmdCode` determine `legacyEstimationFlag`, which in turn determines `isNetWgtEstimated` (D5). | ESTIMATION_FLAG |
| HS_CHAPTER_YEAR is replaced | In HS_CHAPTER_YEAR, `refYear` determines `classificationCode` (D3), and `classificationCode` with `cmdCode` determines `cmdDesc` (D4). The description therefore depends on the classification, not on the year, so it moves to a table keyed by (`classificationCode`, `cmdCode`): 475 rows become 190. | HS_CHAPTER_DESCRIPTION |
| Parent tables added | The classification code and the chapter code each need a parent table so that foreign keys can be enforced. | CLASSIFICATION, HS_CHAPTER |

Final tables with real rows:

**CLASSIFICATION** (2 rows):

| classificationCode |
|---|
| H4 |
| H6 |


**REPORTING_PERIOD** (5 rows, with the start date taken from `refPeriodId`):

| refYear | refPeriodId | classificationCode |
|---|---|---|
| 2021 | 20210101 | H4 |
| 2022 | 20220101 | H4 |
| 2023 | 20230101 | H6 |
| 2024 | 20240101 | H6 |
| 2025 | 20250101 | H6 |


**PARTNER** (5 of 8 rows):

| partnerCode | partnerISO | partnerDesc |
|---|---|---|
| 0 | W00 | World |
| 156 | CHN | China |
| 180 | COD | Dem. Rep. of the Congo |
| 404 | KEN | Kenya |
| 784 | ARE | United Arab Emirates |


**HS_CHAPTER** (4 of 95 rows):

| cmdCode |
|---|
| 1 |
| 2 |
| 3 |
| 84 |


**HS_CHAPTER_DESCRIPTION** (190 rows; 4 shown):

| classificationCode | cmdCode | cmdDesc |
|---|---|---|
| H4 | 24 | Tobacco and manufactured tobacco… |
| H4 | 84 | Nuclear reactors, boilers, machin… |
| H6 | 84 | Machinery and mechanical applianc… |
| H6 | 87 | Vehicles; other than railway or t… |


**ESTIMATION_FLAG** (2 rows):

| legacyEstimationFlag | isNetWgtEstimated |
|---|---|
| 0 | False |
| 4 | True |


**IMPORT_RECORD** (3,375 rows; the same five records):

| refYear | partnerCode | cmdCode | cifvalue | legacyEstimationFlag |
|---|---|---|---|---|
| 2021 | 156 | 84 | 78,482,718.70 | 0 |
| 2023 | 156 | 84 | 164,610,413.40 | 0 |
| 2022 | 404 | 87 | 697,964.28 | 0 |
| 2025 | 0 | 24 | 9,885,911.25 | 0 |
| 2024 | 800 | 15 | 1,322,792.80 | 0 |


Every table is now in 3NF: each non-key column depends on the key, the whole key, and nothing but the key.

## 4. Field mapping (all 47 raw fields)

Type conversions here become the cleaning checklist for Phase IV.

| Raw field | Target (table.column) | Conversion or reason dropped |
|---|---|---|
| typeCode | Dropped | Same value in all 3,375 rows: `C` |
| freqCode | Dropped | Same value in all 3,375 rows: `A` |
| refPeriodId | REPORTING_PERIOD.period_start_date | Number 20210101 to DATE |
| refYear | REPORTING_PERIOD.period_year; IMPORT_RECORD.period_year | Keep as a 4-digit number |
| refMonth | Dropped | Same value in all 3,375 rows: `52` |
| period | Dropped | Identical to `refYear` in all 3,375 rows |
| reporterCode | Dropped | Same value in all 3,375 rows: `646` |
| reporterISO | Dropped | Same value in all 3,375 rows: `RWA` |
| reporterDesc | Dropped | Same value in all 3,375 rows: `Rwanda` |
| flowCode | Dropped | Same value in all 3,375 rows: `M` |
| flowDesc | Dropped | Same value in all 3,375 rows: `Import` |
| partnerCode | PARTNER.partner_code; IMPORT_RECORD.partner_code | Keep as number |
| partnerISO | PARTNER.partner_iso | Text; the world total uses the non-standard code `W00` (flag it) |
| partnerDesc | PARTNER.partner_name | Text; trim spaces |
| partner2Code | Dropped | Same value in all 3,375 rows: `0` |
| partner2ISO | Dropped | Same value in all 3,375 rows: `W00` |
| partner2Desc | Dropped | Same value in all 3,375 rows: `World` |
| classificationCode | CLASSIFICATION.classification_code; REPORTING_PERIOD.classification_code; HS_CHAPTER_DESCRIPTION.classification_code | Text (H4, H6) |
| classificationSearchCode | Dropped | Same value in all 3,375 rows: `HS` |
| isOriginalClassification | Dropped | Same value in all 3,375 rows: `True` |
| cmdCode | HS_CHAPTER.chapter_code; IMPORT_RECORD.chapter_code; HS_CHAPTER_DESCRIPTION.chapter_code | Number to 2-character text; pad with a leading zero (1 becomes 01) in 306 rows |
| cmdDesc | HS_CHAPTER_DESCRIPTION.description | Text; keep semicolons; longest is 233 characters |
| aggrLevel | Dropped | Same value in all 3,375 rows: `2` |
| isLeaf | Dropped | Same value in all 3,375 rows: `False` |
| customsCode | Dropped | Same value in all 3,375 rows: `C00` |
| customsDesc | Dropped | Same value in all 3,375 rows: `TOTAL CPC` |
| mosCode | Dropped | Same value in all 3,375 rows: `0` |
| motCode | Dropped | Same value in all 3,375 rows: `0` |
| motDesc | Dropped | Same value in all 3,375 rows: `TOTAL MOT` |
| qtyUnitCode | Dropped | Same value in all 3,375 rows: `-1` |
| qtyUnitAbbr | Dropped | Same value in all 3,375 rows: missing in every row |
| qty | Dropped | Same value in all 3,375 rows: `0` |
| isQtyEstimated | Dropped | Same value in all 3,375 rows: `False` |
| altQtyUnitCode | Dropped | Same value in all 3,375 rows: `-1` |
| altQtyUnitAbbr | Dropped | Same value in all 3,375 rows: missing in every row |
| altQty | Dropped | Same value in all 3,375 rows: `0` |
| isAltQtyEstimated | Dropped | Same value in all 3,375 rows: `False` |
| netWgt | Dropped | 0 in 3,370 rows and missing in 5 rows: no usable weight |
| isNetWgtEstimated | ESTIMATION_FLAG.is_estimated | True/False text to Y/N |
| grossWgt | Dropped | Same value in all 3,375 rows: `0` |
| isGrossWgtEstimated | Dropped | Same value in all 3,375 rows: `False` |
| cifvalue | IMPORT_RECORD.cif_value_usd | Decimal number in US dollars; 117 values below 100 |
| fobvalue | Dropped | Missing in 2,682 rows and equal to 0 in the other 693 rows (all of 2022): no usable value |
| primaryValue | Dropped | Identical to `cifvalue` in all 3,375 rows |
| legacyEstimationFlag | IMPORT_RECORD.estimation_flag; ESTIMATION_FLAG.flag_code | Number (0 or 4) |
| isReported | Dropped | Same value in all 3,375 rows: `False` |
| isAggregate | Dropped | Same value in all 3,375 rows: `True` |


11 fields are kept and 36 are dropped (32 constants, `period`, `netWgt`, `fobvalue` and `primaryValue`).

## 5. Five-minute demonstration: one record, followed to the 3NF tables

**Raw record:** year 2022, partner Kenya, chapter 87 (vehicles), imported value in US dollars.

| Raw value | Raw field | Goes to |
|---|---|---|
| 2022 | refYear | REPORTING_PERIOD.period_year and IMPORT_RECORD.period_year |
| 20220101 | refPeriodId | REPORTING_PERIOD.period_start_date (2022-01-01) |
| H4 | classificationCode | REPORTING_PERIOD.classification_code; also CLASSIFICATION |
| 404 / KEN / Kenya | partnerCode / partnerISO / partnerDesc | PARTNER (one row, shared by all Kenya records) |
| 87 | cmdCode | HS_CHAPTER.chapter_code = 87 and IMPORT_RECORD.chapter_code |
| Vehicles; other than railway or tramway rolling stock, and… | cmdDesc | HS_CHAPTER_DESCRIPTION (H4, 87) |
| 697,964.28 | cifvalue | IMPORT_RECORD.cif_value_usd |
| 0 / False | legacyEstimationFlag / isNetWgtEstimated | IMPORT_RECORD.estimation_flag; ESTIMATION_FLAG |
| (not kept) | 32 constant columns, `period`, `netWgt`, `fobvalue`, `primaryValue` | Dropped (see section 4) |