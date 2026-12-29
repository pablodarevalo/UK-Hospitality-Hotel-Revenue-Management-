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

## Block 3 — Revenue & Channel Economics

**File:** [`sql/03_revenue_analysis.sql`](sql/03_revenue_analysis.sql)

### Objectives
- Compare realized vs. non-realized room revenue across booking statuses.
- Evaluate ADR, gross vs. net revenue, and effective commission rates by booking channel.
- Measure revenue contribution by market segment, property, brand tier, and room type (vs. base rack rate).
- Quantify ancillary folio spend and its share of total realized revenue.

> **Inclusion Rule:** All realized revenue KPIs filter `booking_status = 'Checked-Out'` (4,188 completed stays).

### Key Findings

#### 1. Realized vs. Non-Realized Revenue (by Status)
| Status | Reservations | Gross Revenue (GBP) | Commission (GBP) | Net Revenue (GBP) |
| :--- | :---: | :---: | :---: | :---: |
| **Checked-Out** | 4,188 | £2,310,259.66 | £170,522.97 | £2,139,736.69 |
| **No-Show** | 134 | £32,071.68 | £2,400.42 | £29,671.26 |
| **Cancelled** | 878 | £0.00 | £0.00 | £0.00 |

#### 2. Channel Economics (`Checked-Out`)
| Booking Channel | Stays | Avg. ADR | Gross Rev. (GBP) | Commission (GBP) | Net Rev. (GBP) | Eff. Commission |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Direct Website** | 1,051 | £247.00 | £609,832.80 | £0.00 | £609,832.80 | 0% |
| **OTA - Booking.com** | 849 | £256.85 | £500,617.45 | £75,092.52 | £425,524.93 | 15% |
| **Corporate GDS** | 1,039 | £222.66 | £432,609.89 | £34,608.77 | £398,001.12 | 8% |
| **OTA - Expedia** | 581 | £253.13 | £357,775.06 | £60,821.68 | £296,953.38 | 17% |
| **Loyalty Mobile App** | 394 | £261.36 | £234,291.64 | £0.00 | £234,291.64 | 0% |
| **Phone / Walk-In** | 274 | £263.35 | £175,132.82 | £0.00 | £175,132.82 | 0% |

#### 3. Market Segment Performance (`Checked-Out`)
| Market Segment | Stays | Avg. ADR | Net Revenue (GBP) | Net Rev. / Stay |
| :--- | :---: | :---: | :---: | :---: |
| **Leisure Transient** | 1,931 | £254.35 | £1,188,968.75 | £615.73 |
| **Corporate Transient** | 1,039 | £222.66 | £398,001.12 | £383.06 |
| **Weekend Getaway** | 729 | £250.65 | £313,907.89 | £430.60 |
| **Group / Conference** | 489 | £257.67 | £238,858.93 | £488.46 |

#### 4. Ancillary Spend & Total Realized Revenue Mix (`Checked-Out`)
- **Net Room Revenue:** £2,139,736.69 (88.15%)
- **Ancillary Folio Spend:** £287,605.13 (**11.85%**)
  - **F&B:** £135,678.58 (2,375 charges | avg. £57.13)
  - **Spa & Leisure:** £69,706.64 (469 charges | avg. £148.63)
  - **Front Office Upsell:** £54,078.66 (873 charges | avg. £61.95)
  - **Transport & Parking:** £28,141.25 (801 charges | avg. £35.13)
- **Total Realized Revenue:** **£2,427,341.82**

#### 5. Top Properties & Room Types Highlights (`Checked-Out`)
- **Top Revenue Property:** *The Kensington Grand* (£574,471.25 net | 917 stays | £302.45 ADR), while *Cotswolds Manor & Spa* achieved the highest ADR (£325.45) and *Canary Wharf Executive Suites* led in volume (1,005 stays).
- **Room Type Pricing Power:** Every room category realized an ADR above its base rack rate, ranging from **119.2%** (*Signature Suite*, £500.54 vs. £420 rack) to **124.2%** (*Family Studio*, £298.01 vs. £240 rack).
## Block 4 — Guest Profile & Experience

**File:** [`sql/04_guests_and_reviews.sql`](sql/04_guests_and_reviews.sql)

### Objectives
- Profile guests across loyalty tiers and corporate account status.
- Measure post-stay review coverage on completed stays (`Checked-Out`).
- Evaluate overall satisfaction, sub-ratings, and NPS segmentation.
- Compare review scores and NPS across properties, booking channels, and loyalty tiers.

### Key Findings

| Metric / Segment | Value | Notes |
| :--- | :---: | :--- |
| **Review Response Rate** | `36.70%` | `1,537` reviewed stays out of `4,188` `Checked-Out` reservations. |
| **Avg. Overall Rating** | `4.14` | Cleanliness: `4.31` \| Staff: `4.26` \| Comfort: `4.09` \| Value: `3.89`. |
| **Avg. NPS Score** | `7.95` | Passives: `53.42%` (`821`) \| Promoters: `34.42%` (`529`) \| Detractors: `12.17%` (`187`). |
| **Top-Rated Property** | *Royal Mile Boutique Hotel* | `4.33` rating \| `8.39` NPS (`216` reviews); *Canary Wharf* leads volume (`350`). |
| **Top Loyalty Tier (Quality)** | `Platinum` | `4.20` rating \| `8.04` NPS (`431` stays, `£227,271.96` net room revenue). |

#### Guest Satisfaction & NPS by Booking Channel
| Booking Channel | Reviews | Avg. Rating | Avg. Value | Avg. NPS |
| :--- | :---: | :---: | :---: | :---: |
| **Direct Website** | 421 | 4.12 | 3.91 | 7.96 |
| **Corporate GDS** | 362 | 4.11 | 3.83 | 7.82 |
| **OTA - Booking.com** | 294 | 4.16 | 3.93 | 8.04 |
| **OTA - Expedia** | 204 | 4.15 | 3.87 | 8.00 |
| **Loyalty Mobile App** | 158 | 4.13 | 3.92 | 7.91 |
| **Phone / Walk-In** | 98 | 4.22 | 3.91 | 8.01 |

> **Product / CX Takeaway:** Value for money (`3.89`) is the lowest-scoring sub-rating across the portfolio, and over half of respondents (`53.42%`) sit in the Passive NPS band—a clear lever for targeted upsells and service recovery.

## Executive Takeaways & Recommendations

1. **Protect Direct Channel Share:** Direct bookings (`Direct Website`, `Loyalty Mobile App`, and `Phone / Walk-In`) carry **0% commission**, while `OTA - Booking.com` (15%) and `OTA - Expedia` (17%) accounted for **£135,914.20** in commissions combined. Shifting even a small share of repeat OTA guests to direct channels directly improves net margin.
2. **Focus on Ancillary Growth:** Ancillary spend contributes **11.85%** (**£287,605.13**) of total realized revenue. *F&B* drives volume, while *Spa & Leisure* offers the highest average ticket (**£148.63**)—bundling spa or upsell offers into *Leisure Transient* stays (highest net revenue per stay at **£615.73**) is a clear growth lever.
3. **Convert Passives into Promoters:** Over half of reviewed guests (**53.42%**) fall in the Passive NPS segment, and *Value for Money* (**3.89**) is the lowest-scoring sub-rating. Targeted service improvements and tailored loyalty perks—especially for *Corporate GDS* guests (lowest value score at **3.83**)—can lift both NPS and repeat direct bookings.
4. **Maintain Data Hygiene:** While `reservations` passed all null, date-logic, and referential-integrity checks, standardizing the capture of `guests.nationality` (currently **16 `NULL` records**) will keep future market segmentation complete.
