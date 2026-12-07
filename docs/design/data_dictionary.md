# Data Dictionary (logical design)

**Project:** Cross-Border Trade and Import Cost Intelligence System
**Source data:** UN Comtrade, Rwanda imports by HS chapter and partner, 2021 to 2025
**Notation:** PK = primary key, FK = foreign key, Required = value must be present, Unique = no two rows may share the value. Oracle data types and sizes are added in Phase IV.

## Tables at a glance

| Table | Rows expected | Purpose |
|---|---|---|
| CLASSIFICATION | 2 | HS classification versions (H4, H6) |
| REPORTING_PERIOD | 5 | The years in the data and the HS version used in each |
| PARTNER | 8 | Partner countries and the world total |
| HS_CHAPTER | 95 | Product chapters (2-digit HS codes) |
| HS_CHAPTER_DESCRIPTION | 190 | Wording of each chapter in each HS version |
| ESTIMATION_FLAG | 2 | Meaning of the estimation code |
| IMPORT_RECORD | 3,375 | Imports of one chapter from one partner in one year |

## 1. CLASSIFICATION

| Column | Meaning | Key | Required | Unique |
|---|---|---|---|---|
| classification_code | Code of the HS classification version (H4, H6) | PK | Yes | Yes |

## 2. REPORTING_PERIOD

| Column | Meaning | Key | Required | Unique |
|---|---|---|---|---|
| period_year | The year of the trade data (for example 2023) | PK | Yes | Yes |
| period_start_date | First day of the period, taken from the source period code (for example 2023-01-01) | | Yes | Yes |
| classification_code | HS version used to report that year | FK to CLASSIFICATION | Yes | No |

## 3. PARTNER

| Column | Meaning | Key | Required | Unique |
|---|---|---|---|---|
| partner_code | Numeric code of the partner in UN Comtrade (0 = world total) | PK | Yes | Yes |
| partner_iso | Three-letter code of the partner (the world total uses the non-standard code W00) | | Yes | Yes |
| partner_name | Name of the partner as written in the source | | Yes | Yes |

## 4. HS_CHAPTER

| Column | Meaning | Key | Required | Unique |
|---|---|---|---|---|
| chapter_code | Two-character HS chapter code (01 to 97), with the leading zero kept | PK | Yes | Yes |

## 5. HS_CHAPTER_DESCRIPTION

| Column | Meaning | Key | Required | Unique |
|---|---|---|---|---|
| classification_code | HS version this wording belongs to | PK, FK to CLASSIFICATION | Yes | Part of the key |
| chapter_code | The chapter being described | PK, FK to HS_CHAPTER | Yes | Part of the key |
| description | Official wording of the chapter in that HS version | | Yes | No |

## 6. ESTIMATION_FLAG

| Column | Meaning | Key | Required | Unique |
|---|---|---|---|---|
| flag_code | Estimation code from the source (0 or 4) | PK | Yes | Yes |
| is_estimated | Whether the value was estimated by the data provider (Y or N); 4 means estimated | | Yes | No |

## 7. IMPORT_RECORD

| Column | Meaning | Key | Required | Unique |
|---|---|---|---|---|
| period_year | Year in which the goods were imported | PK, FK to REPORTING_PERIOD | Yes | Part of the key |
| partner_code | Partner the goods came from | PK, FK to PARTNER | Yes | Part of the key |
| chapter_code | Product chapter of the goods | PK, FK to HS_CHAPTER | Yes | Part of the key |
| cif_value_usd | Value of the imports in US dollars, including cost, insurance and freight | | Yes | No |
| estimation_flag | Estimation code attached to the record | FK to ESTIMATION_FLAG | Yes | No |

## Relationships, cardinality and optionality (for the ERD)

| # | Parent | Child | Cardinality | Parent side | Child side |
|---|---|---|---|---|---|
| R1 | CLASSIFICATION | REPORTING_PERIOD | one to many | A period has exactly one classification (mandatory) | A classification may be used by zero or more periods (optional) |
| R2 | CLASSIFICATION | HS_CHAPTER_DESCRIPTION | one to many | A description belongs to exactly one classification (mandatory) | A classification has zero or more descriptions (optional) |
| R3 | HS_CHAPTER | HS_CHAPTER_DESCRIPTION | one to many | A description describes exactly one chapter (mandatory) | A chapter has zero or more descriptions (optional) |
| R4 | REPORTING_PERIOD | IMPORT_RECORD | one to many | A record belongs to exactly one period (mandatory) | A period has zero or more records (optional) |
| R5 | PARTNER | IMPORT_RECORD | one to many | A record has exactly one partner (mandatory) | A partner has zero or more records (optional) |
| R6 | HS_CHAPTER | IMPORT_RECORD | one to many | A record concerns exactly one chapter (mandatory) | A chapter has zero or more records (optional) |
| R7 | ESTIMATION_FLAG | IMPORT_RECORD | one to many | A record has exactly one flag (mandatory) | A flag is used by zero or more records (optional) |

**Many-to-many links resolved by junction tables**
- CLASSIFICATION and HS_CHAPTER are linked many-to-many (a chapter exists in several versions, and a version contains many chapters). HS_CHAPTER_DESCRIPTION resolves it and carries the description.
- PARTNER and HS_CHAPTER are linked many-to-many for each period (a partner supplies many chapters, and a chapter comes from many partners). IMPORT_RECORD resolves it and carries the value.

## Business rules noted for later phases

- The world total (partner_code 0) is an aggregate, not a country. It must be flagged or excluded when summing across partners, to avoid double counting.
- Phase IV must convert the chapter code from number to two-character text (1 becomes 01).
- Phase IV must load the period start date from the source period code (20210101 becomes 2021-01-01) and the estimated flag from True/False to Y/N.
