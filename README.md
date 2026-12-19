# Food-Delivery-Delay-Driver-Analysis

An operational analysis of **15,000 food delivery orders** (**1,420 delayed**; **9.47% baseline delay rate**) identifying what drives late deliveries and where ETA promises break down.

---

## Business Task

Identify which internal operational factors drive late deliveries across the network so operations, dispatch, and product teams can improve routing, capacity planning, and ETA accuracy.

---

## Key Findings

### Delays Are Driven by Compounding Peak Long-Haul Pressure
Delivery delays are not evenly distributed—they spike when **long-distance orders (`>27 km`)** collide with **peak meal rushes (`Lunch` and `Dinner`)**.

* **Primary Driver — Delivery Distance (`>27 km`):** **10.3%** delay rate (`512` / `4,975`), the strongest single-variable signal.
* **Secondary Driver — Meal Rush Hours:** **Lunch (`10.1%`)** and **Dinner (`10.0%`)** consistently exceed off-peak windows (`8.9%` during Breakfast and Late Night).
* **Compounding Effect (`Distance × Time of Day`):**
  * **Long + Lunch:** **12.1%** delay rate (`123` / `1,018`, `+0.27` min avg ETA gap)
  * **Long + Dinner:** **11.4%** delay rate (`143` / `1,251`, `+0.30` min avg ETA gap)
* **Ruled Out / Minor Factors:** Kitchen prep showed only a mild nudge (`9.8%` on long prep). Weather, traffic, courier experience, and courier rating remained largely flat across tiers and did not explain the delay spikes.

---

## Data Quality Note

* **`order_day_of_week` Anomaly:** The column reconciles to all 15,000 orders and 1,420 delays, but only contains values `1–6` rather than 7 days. Bucket `1` holds **4,306 orders**—roughly double each of the other buckets (`2,104–2,167`). Because two calendar days appear to be collapsed into one value, day-of-week conclusions were excluded from the final findings and flagged for upstream verification.

---

## Recommendations

1. **Apply Dynamic ETA Buffers:** Replace flat estimation rules during peak meal rushes with targeted ETA buffers for orders **`>27 km`** placed during **Lunch** and **Dinner** to absorb the `+0.27` to `+0.30` minute average overrun and protect customer trust.
2. **Prioritize Peak Long-Haul Dispatch:** Proactively allocate courier capacity or adjust batching/radius rules for long-distance orders during meal-rush windows to pull the `11.4%–12.1%` spike back toward the `9%` range.
3. **Audit `order_day_of_week` Encoding:** Escalate the collapsed day-of-week mapping to the data engineering team before using calendar-day trends for staffing or scheduling decisions.

---

## Project Contents

* `presentation/` — Executive slide deck covering the business task, factor investigation, compounding spike, data quality caveat, and recommendations.
* `analysis/delay_drivers_analysis.sql` — Consolidated query script using a `base_orders` CTE with purpose comments and BigQuery execution notes.
