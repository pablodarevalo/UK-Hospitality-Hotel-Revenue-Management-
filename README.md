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
