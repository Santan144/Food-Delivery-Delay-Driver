
-- ============================================================================
-- Food Delivery Delay Analysis — Consolidated Portfolio SQL Script
-- Tables:
--   `expanded-future-511221-k9.food_delivery_data.orders` (o)
--   `expanded-future-511221-k9.food_delivery_data.delivery_conditions` (dc)
-- ============================================================================

-- Build a clean, reusable base layer with derived operational buckets.
-- Purpose: Standardize raw order, condition, and courier fields into consistent
-- operational tiers so all suspected delay drivers (prep time, weather, traffic,
-- courier rating/experience, distance, and meal-rush windows) can be tested
-- and cross-checked without repeating CASE logic or joins.
WITH base_orders AS (
  SELECT
    o.order_id,
    o.order_hour,
    o.preparation_time_minutes,
    o.delayed_delivery_flag,
    o.delivery_time_minutes,
    o.estimated_delivery_time,
    (o.delivery_time_minutes - o.estimated_delivery_time) AS time_gap_min,
    dc.weather_severity_score,
    dc.traffic_level_score,
    dc.delivery_partner_rating,
    dc.delivery_partner_experience_years,
    dc.delivery_distance_km,

    -- Kitchen prep buckets
    CASE
      WHEN o.preparation_time_minutes <= 20 THEN 'Short prep'
      WHEN o.preparation_time_minutes <= 35 THEN 'Medium prep'
      ELSE 'Long prep'
    END AS prep_time_bucket,

    -- Weather severity buckets
    CASE
      WHEN dc.weather_severity_score <= 3 THEN 'Calm'
      WHEN dc.weather_severity_score <= 6 THEN 'Moderate'
      ELSE 'Severe'
    END AS weather_severity,

    -- Traffic level buckets
    CASE
      WHEN dc.traffic_level_score <= 3 THEN 'Low traffic'
      WHEN dc.traffic_level_score <= 6 THEN 'Medium traffic'
      ELSE 'High traffic'
    END AS traffic_level,

    -- Courier rating buckets
    CASE
      WHEN dc.delivery_partner_rating <= 2 THEN 'low'
      WHEN dc.delivery_partner_rating <= 4 THEN 'medium'
      ELSE 'high'
    END AS courier_rate,

    -- Courier experience buckets
    CASE
      WHEN dc.delivery_partner_experience_years <= 2 THEN 'Junior'
      WHEN dc.delivery_partner_experience_years <= 5 THEN 'Mid-level'
      WHEN dc.delivery_partner_experience_years <= 10 THEN 'Senior'
      ELSE 'Veteran'
    END AS experience_level,

    -- Delivery distance buckets (>27 km long-haul signal)
    CASE
      WHEN dc.delivery_distance_km <= 13 THEN 'Short'
      WHEN dc.delivery_distance_km <= 27 THEN 'Medium'
      ELSE 'Long'
    END AS distance_level,

    -- Meal-rush / time-of-day buckets
    CASE
      WHEN o.order_hour <= 4 THEN 'Late Night'
      WHEN o.order_hour <= 10 THEN 'Breakfast'
      WHEN o.order_hour <= 15 THEN 'Lunch'
      WHEN o.order_hour <= 17 THEN 'Afternoon'
      ELSE 'Dinner'
    END AS time_of_day

  FROM `expanded-future-511221-k9.food_delivery_data.orders` AS o
  LEFT JOIN `expanded-future-511221-k9.food_delivery_data.delivery_conditions` AS dc
    ON o.order_id = dc.order_id
)

-- 1. Prep time check
SELECT
  prep_time_bucket AS ptm,
  COUNT(*) AS total_orders,
  COUNTIF(delayed_delivery_flag) AS delay_count,
  ROUND(COUNTIF(delayed_delivery_flag) / COUNT(*), 3) AS delay_rate,
  ROUND(AVG(time_gap_min), 2) AS avg_time_gap
FROM base_orders
GROUP BY prep_time_bucket;

-- 2. Weather check
SELECT
  weather_severity,
  COUNT(*) AS total_orders,
  COUNTIF(delayed_delivery_flag) AS delay_count,
  ROUND(COUNTIF(delayed_delivery_flag) / COUNT(*), 3) AS delay_rate,
  ROUND(AVG(time_gap_min), 2) AS avg_time_gap
FROM base_orders
GROUP BY weather_severity;

-- 3. Traffic check
SELECT
  traffic_level,
  COUNT(*) AS total_orders,
  COUNTIF(delayed_delivery_flag) AS delay_count,
  ROUND(COUNTIF(delayed_delivery_flag) / COUNT(*), 3) AS delay_rate,
  ROUND(AVG(time_gap_min), 2) AS avg_time_gap
FROM base_orders
GROUP BY traffic_level;

-- 4. Courier rating check
SELECT
  courier_rate,
  COUNT(*) AS total_orders,
  COUNTIF(delayed_delivery_flag) AS delay_count,
  ROUND(COUNTIF(delayed_delivery_flag) / COUNT(*), 3) AS delay_rate,
  ROUND(AVG(time_gap_min), 2) AS avg_time_gap
FROM base_orders
GROUP BY courier_rate;

-- 5. Courier experience check
SELECT
  experience_level,
  COUNT(*) AS total_orders,
  COUNTIF(delayed_delivery_flag) AS delay_count,
  ROUND(COUNTIF(delayed_delivery_flag) / COUNT(*), 3) AS delay_rate,
  ROUND(AVG(time_gap_min), 2) AS time_gap
FROM base_orders
GROUP BY experience_level;

-- 6. Distance check
SELECT
  distance_level,
  COUNT(*) AS total_orders,
  COUNTIF(delayed_delivery_flag) AS delay_count,
  ROUND(COUNTIF(delayed_delivery_flag) / COUNT(*), 3) AS delay_rate,
  ROUND(AVG(time_gap_min), 2) AS time_gap
FROM base_orders
GROUP BY distance_level;

-- 7. Time-of-day check
SELECT
  time_of_day,
  COUNT(*) AS total_orders,
  COUNTIF(delayed_delivery_flag) AS delay_count,
  ROUND(COUNTIF(delayed_delivery_flag) / COUNT(*), 3) AS delay_rate,
  ROUND(AVG(time_gap_min), 2) AS time_gap
FROM base_orders
GROUP BY time_of_day;

-- 8. Compounding check: Distance x Time of Day
SELECT
  distance_level,
  time_of_day,
  COUNT(*) AS total_orders,
  COUNTIF(delayed_delivery_flag) AS delay_count,
  ROUND(COUNTIF(delayed_delivery_flag) / COUNT(*), 2) AS delay_rate,
  ROUND(AVG(time_gap_min), 2) AS avg_time_gap
FROM base_orders
GROUP BY distance_level, time_of_day;
