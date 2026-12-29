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

/* =====================================================================
   BLOCK 1: DATA STRUCTURE & QUALITY AUDIT
   Purpose: Explore schema fields, row counts, duplicates, date range,
            and null values across key tables.
   ===================================================================== */

-- 1. Preview available fields in each table
SELECT * FROM properties LIMIT 5;
/* Fields: property_id, property_name, brand_tier, city, region, total_rooms, has_spa, has_conference_center, opened_year */

SELECT * FROM reservations LIMIT 5;
/* Fields: reservation_id, property_id, guest_id, room_type_id, booking_date, checkin_date, checkout_date,
   lead_time_days, nights_stayed, adults, children, booking_channel, market_segment, rate_plan_code,
   booking_status, cancellation_date, adr_gbp, gross_room_revenue_gbp, channel_commission_gbp, net_room_revenue_gbp */

SELECT * FROM room_types LIMIT 5;
/* Fields: room_type_id, room_type_name, bed_configuration, max_occupancy, room_size_sqm, base_rack_rate_gbp */

SELECT * FROM ancillary_spend LIMIT 5;
/* Fields: folio_charge_id, reservation_id, property_id, guest_id, charge_date, revenue_center, charge_description, amount_gbp */

SELECT * FROM guests LIMIT 5;
/* Fields: guest_id, guest_name, nationality, loyalty_tier, is_corporate_account, member_since */

SELECT * FROM guest_reviews LIMIT 5;
/* Fields: review_id, reservation_id, property_id, guest_id, submitted_date, cleanliness_rating,
   staff_services_rating, room_comfort_rating, value_for_money_rating, overall_rating, nps_score */


-- 2. Total reservations and duplicate primary key check
SELECT 
    COUNT(*) AS total_rows,
    COUNT(DISTINCT reservation_id) AS unique_reservations
FROM reservations;
/* Finding: 5,200 total rows and 5,200 unique reservation_id values (no duplicates). */


-- 3. Booking date range (analysis window)
SELECT
    MIN(booking_date) AS first_booking,
    MAX(booking_date) AS last_booking
FROM reservations;
/* Finding: Booking dates span from 2024-07-29 to 2026-10-27. */


-- 4. Reservations by booking year
SELECT 
    YEAR(booking_date) AS booking_year,
    COUNT(*) AS total_reservations
FROM reservations
GROUP BY YEAR(booking_date)
ORDER BY booking_year;


-- 5. Cancellations by cancellation year (excluding non-cancelled reservations)
SELECT 
    YEAR(cancellation_date) AS cancellation_year,
    COUNT(*) AS total_cancellations
FROM reservations
WHERE cancellation_date IS NOT NULL
GROUP BY YEAR(cancellation_date)
ORDER BY cancellation_year;


-- 6. Guest nationality distribution & missing value check
SELECT 
    nationality,
    COUNT(*) AS total_guests
FROM guests
GROUP BY nationality
ORDER BY total_guests DESC;
/* Note: Using COUNT(*) instead of COUNT(nationality) exposes the actual count of NULL rows. */
