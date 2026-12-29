/* ------------
   BLOCK 1: DATA STRUCTURE & QUALITY AUDIT
   Purpose: Explore schema fields, row counts, duplicates, date range,
            and null values across key tables.
   ------------*/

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

-- 7. Null audit on critical columns in reservations
SELECT
    SUM(property_id IS NULL) AS null_property_id,
    SUM(guest_id IS NULL) AS null_guest_id,
    SUM(room_type_id IS NULL) AS null_room_type_id,
    SUM(booking_date IS NULL) AS null_booking_date,
    SUM(checkin_date IS NULL) AS null_checkin_date,
    SUM(checkout_date IS NULL) AS null_checkout_date,
    SUM(booking_status IS NULL) AS null_booking_status,
    SUM(adr_gbp IS NULL) AS null_adr,
    SUM(gross_room_revenue_gbp IS NULL) AS null_gross_rev,
    SUM(channel_commission_gbp IS NULL) AS null_commission,
    SUM(net_room_revenue_gbp IS NULL) AS null_net_rev
FROM reservations;


-- 8. Date & stay-duration consistency checks
SELECT
    SUM(checkout_date < checkin_date) AS checkout_before_checkin,
    SUM(checkin_date < booking_date) AS checkin_before_booking,
    SUM(nights_stayed <= 0 OR nights_stayed IS NULL) AS invalid_nights_stayed,
    SUM(DATEDIFF(checkout_date, checkin_date) <> nights_stayed) AS nights_mismatch_with_dates
FROM reservations;


-- 9. Referential integrity / orphan key checks
SELECT 'ancillary_without_reservation' AS check_name, COUNT(*) AS orphan_rows
FROM ancillary_spend a
LEFT JOIN reservations r ON a.reservation_id = r.reservation_id
WHERE r.reservation_id IS NULL
UNION ALL
SELECT 'reviews_without_reservation', COUNT(*)
FROM guest_reviews gr
LEFT JOIN reservations r ON gr.reservation_id = r.reservation_id
WHERE r.reservation_id IS NULL
UNION ALL
SELECT 'reservations_without_guest', COUNT(*)
FROM reservations r
LEFT JOIN guests g ON r.guest_id = g.guest_id
WHERE g.guest_id IS NULL
UNION ALL
SELECT 'reservations_without_property', COUNT(*)
FROM reservations r
LEFT JOIN properties p ON r.property_id = p.property_id
WHERE p.property_id IS NULL
UNION ALL
SELECT 'reservations_without_room_type', COUNT(*)
FROM reservations r
LEFT JOIN room_types rt ON r.room_type_id = rt.room_type_id
WHERE rt.room_type_id IS NULL;


-- 10. Domain & category checks (booking_status, booking_channel, market_segment)
SELECT booking_status, COUNT(*) AS rows_count
FROM reservations
GROUP BY booking_status
ORDER BY rows_count DESC;

SELECT booking_channel, COUNT(*) AS rows_count
FROM reservations
GROUP BY booking_channel
ORDER BY rows_count DESC;

SELECT market_segment, COUNT(*) AS rows_count
FROM reservations
GROUP BY market_segment
ORDER BY rows_count DESC;


-- 11. Catalog coverage (properties & room_types referenced in reservations)
SELECT
    (SELECT COUNT(*) FROM properties) AS total_properties_catalog,
    (SELECT COUNT(DISTINCT property_id) FROM reservations) AS properties_in_reservations,
    (SELECT COUNT(*) FROM room_types) AS total_room_types_catalog,
    (SELECT COUNT(DISTINCT room_type_id) FROM reservations) AS room_types_in_reservations;

