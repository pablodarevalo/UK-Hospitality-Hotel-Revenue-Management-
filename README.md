#  SQL Data Analysis - UK Hospitality Hotel Revenue Management 

## Overview

This SQL data analysis project explores a specialized **star-schema dataset** designed for hotel revenue management, hospitality analytics, and business intelligence. The dataset models a portfolio of **6 UK hotel properties** across **Luxury, Upscale, and Midscale** tiers, capturing key operational and financial dimensions:

* **Reservations:** Booking details, stay patterns, and demand behavior.
* **Channel Distribution Economics:** Performance and cost dynamics across booking channels.
* **Ancillary Folio Spend:** Additional guest revenue beyond room rates.
* **Guest Satisfaction:** Post-stay survey results linked to the guest experience.

## Analysis Structure & How to Navigate

To keep the exploratory analysis clear and easy to follow, the SQL scripts are organized into sequential analytical blocks:

1. **Block 1 — Data Structure & Quality Audit** (`01_data_audit.sql`)  
   Row counts, primary key checks, null/duplicate validation, date ranges, and schema consistency across the star schema.
2. **Block 2 — Demand & Booking Trends** (`02_demand_and_trends.sql`)  
   Booking seasonality, lead time behavior, and cohort-based cancellation rates (including like-for-like period comparisons).
3. **Block 3 — Revenue & Channel Economics** (`03_revenue_analysis.sql`)  
   ADR, gross vs. net room revenue, channel commission impact, and ancillary folio spend.
4. **Block 4 — Guest Profile & Experience** (`04_guests_and_reviews.sql`) *(In progress)*  
   Guest demographics, loyalty tiers, corporate accounts, and post-stay review scores / NPS.

> **Note:** Each SQL file is commented with business questions, inclusion rules, and verified findings. This repository is actively updated as new analytical blocks are completed.

## Block 1 — Data Structure & Quality Audit

**File:** [`sql/01_data_audit.sql`](sql/01_data_audit.sql)

### Objectives
- Inspect available fields across the star-schema tables (`properties`, `reservations`, `room_types`, `ancillary_spend`, `guests`, `guest_reviews`).
- Validate row counts, primary key uniqueness, and booking date coverage.
- Audit nulls in critical reservation columns, date/stay-duration consistency, and referential integrity.
- Verify domain values for reservation statuses and full catalog coverage across properties and room types.

### Key Findings

| Check | Result | Notes |
| :--- | :--- | :--- |
| **Total Reservations** | `5,200` | `Checked-Out`: `4,188`, `Cancelled`: `878`, `No-Show`: `134` (no duplicates). |
| **Booking Date Range** | `2024-07-29` to `2026-10-27` | Partial coverage in 2024 and 2026; use matching windows for YoY comparisons. |
| **Critical Column Nulls** | `0` | Verified across IDs, dates, status, ADR, gross revenue, commission, and net revenue. |
| **Date & Stay Consistency** | `0` anomalies | No inverted dates, invalid `nights_stayed`, or `DATEDIFF` mismatches. |
| **Orphan Records** | `0` | Clean joins across `ancillary_spend`, `guest_reviews`, `guests`, `properties`, and `room_types`. |
| **Catalog Coverage** | `6/6` properties, `6/6` room types | All catalog entities are actively referenced in `reservations`. |
| **Guest Records (`guests`)** | `1,531` | `16` records have `nationality` set to `NULL` (exposed using `COUNT(*)`). |

### Top Guest Nationalities
- **United Kingdom:** 730
- **United States:** 221
- **Germany:** 87
- **France:** 67
- **Ireland:** 66
- *Remaining markets + `NULL` (16):* 360

> **Data Quality Note:** Initial checks on `guests.nationality` using `COUNT(nationality)` masked missing values as `0`. Switching to `COUNT(*)` surfaced the **16 `NULL` records**, while `reservations` passed all null, date-logic, referential-integrity, and status-domain checks with zero anomalies.

## Block 2 — Demand & Booking Trends

**File:** [`sql/demand_and_booking_trends.sql`](sql/demand_and_booking_trends.sql)

### Objectives
- Track reservation and cancellation volumes across years (accounting for partial 2024 and 2026 windows).
- Evaluate like-for-like YoY cancellation rate trends through October 27.
- Inspect monthly booking seasonality, lead time, length of stay, and cancellation rates by market segment.

### Key Findings

| Segment / Metric | Reservations | Cancellations | Cancellation Rate | Notes |
| :--- | :---: | :---: | :---: | :--- |
| **YoY Comparison (2025 vs. 2026, ≤ Oct 27)** | 2,392 vs. 2,180 | 411 vs. 352 | 17.18% vs. 16.15% | -1.03 pp like-for-like decline. |
| **Leisure Transient** | 2,411 | 418 | 17.34% | Largest demand segment. |
| **Corporate Transient** | 1,281 | 204 | 15.93% | Lowest cancellation rate among segments. |
| **Weekend Getaway** | 903 | 150 | 16.61% | Moderate cancellation exposure. |
| **Group / Conference** | 605 | 106 | 17.52% | Highest cancellation rate among segments. |

### Stay & Lead Time Summary (by Status)
- **Checked-Out:** 4,188 reservations | avg. lead time: 21.4 days | avg. stay: 2.2 nights | avg. party size: 1.8
- **Cancelled:** 878 reservations | avg. lead time: 22.6 days | avg. stay: 2.1 nights | avg. party size: 1.8
- **No-Show:** 134 reservations | avg. lead time: 23.4 days | avg. stay: 2.1 nights | avg. party size: 1.8

> **Note:** Annual totals cover 130 reservations in 2024, 2,890 in 2025, and 2,180 in 2026 (with 11, 503, and 364 cancellations by cancellation year, respectively). Channel-level breakdown from Query 6 is pending commit.

