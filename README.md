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
- Validate row counts and check for duplicate primary keys.
- Establish the active booking date range for downstream time-based analysis.
- Identify missing (`NULL`) values in key categorical and date columns.

### Key Findings

| Check | Result | Notes |
| :--- | :--- | :--- |
| **Total Reservations** | `5,200` | No duplicate `reservation_id` values (`5,200` distinct). |
| **Booking Date Range** | `2024-07-29` to `2026-10-27` | 2024 and 2026 are partial years; comparisons must use matching timeframes. |
| **Non-Cancelled Reservations** | `4,322` | Identified via `cancellation_date IS NULL` (`878` total cancellations). |
| **Guest Records (`guests`)** | `1,531` | `16` records have `nationality` set to `NULL` (exposed using `COUNT(*)`). |

### Top Guest Nationalities
- **United Kingdom:** 730
- **United States:** 221
- **Germany:** 87
- **France:** 67
- **Ireland:** 66
- *Remaining markets + `NULL` (16):* 360

> **Data Quality Note:** Initial checks on `guests.nationality` using `COUNT(nationality)` masked missing values as `0`. Switching to `COUNT(*)` surfaced the **16 `NULL` records**, ensuring accurate totals for downstream segmentation.

