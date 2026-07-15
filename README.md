# Olist Brazilian E-Commerce — SQL Analysis
![Delivery performance by seller](images/insight1_delivery.png)
![Repeat purchase rate vs benchmark](images/insight2_repeat.png)
![Concentration risk — top 3 sellers](images/insight3_concentration.png)

End-to-end SQL analysis of the Olist Brazilian E-Commerce dataset (100K+ orders across 9 relational tables), uncovering seller performance, customer retention, and concentration-risk insights — each ending in a concrete business recommendation.

**Tools:** MySQL (multi-table JOINs, CTEs, window functions) · Python (matplotlib for visualization)

---

## Dataset

The [Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) is a real, multi-table transactional database. Unlike single-table practice datasets, it requires JOINs across orders, order items, customers, products, and sellers — mirroring how data actually lives inside a real company.

Tables used:
- `olist_orders_dataset` — order status and delivery timestamps
- `olist_order_items_dataset` — price, product, and seller per item
- `olist_customers_dataset` — customer identity mapping
- `olist_products_dataset` — product category
- `olist_sellers_dataset` — seller location

---

## Insight 1 — High order volume alone doesn't cause late delivery; operational capability does

![Delivery performance by seller](images/insight1_delivery.png)

**Observation:** High-volume sellers generally have higher late-delivery rates, but this is not universal. Some sellers handled high order volume (1,548 and 1,155 orders) while keeping late delivery at just **7.3% and 5.9%** — whereas the top-revenue seller's late rate was **11.6%**.

**Insight:** Order volume by itself is not the reason for late deliveries. The gap reflects sellers' **operational efficiency** — some maintain quality even at scale, others don't.

**Business Action:** Allocate more orders to efficient high-volume sellers, and strengthen courier/logistics capacity for weaker performers instead of blindly capping volume.

**SQL practiced:** 3-table JOIN, `CASE WHEN` inside `AVG()` for percentage, `GROUP BY` + `HAVING`, date comparison.

---

## Insight 2 — Repeat purchase rate is critically low (~3%)

![Repeat purchase rate vs benchmark](images/insight2_repeat.png)

**Observation:** The monthly repeat purchase rate is only **1–4%**, while a healthy e-commerce benchmark is 20–30%.

**Insight:** Olist is a marketplace where customers bond with the *seller*, not the platform — so brand loyalty never forms. Customers buy once and forget the platform.

**Business Action:** Build brand identity through branded packaging, follow-up emails, quality assurance, and a loyalty program. Without retention, the platform keeps burning money acquiring new customers — which is 5–7x more expensive than retaining existing ones.

**SQL practiced:** CTE (`WITH`), `MIN()` for first-order date, `DATE_FORMAT` for monthly grouping, `CASE WHEN` flag.

> **Data trap handled:** In this dataset, `customer_id` is regenerated for every order — the true customer identity is `customer_unique_id`. Using `customer_id` would make every customer look "new" and return a 0% repeat rate. This distinction is the core of the analysis.

---

## Insight 3 — Each category depends on a single dominant seller (concentration risk)

![Concentration risk — top 3 sellers](images/insight3_concentration.png)

**Observation:** Within each product category, there is a large revenue gap between the Rank-1 seller and the rest — often 3x or more.

**Insight:** Every category depends heavily on one dominant seller. If that seller leaves, the entire category's revenue would collapse — a classic **concentration risk**.

**Business Action:** Retain top sellers through priority support and better terms, while actively growing Rank-2 and Rank-3 sellers so revenue isn't dependent on a single seller per category.

**SQL practiced:** `RANK() OVER (PARTITION BY ... ORDER BY ...)`, CTE-wrapping (window functions can't be filtered directly in `WHERE`).

---

## Technical Notes

- Data loaded via `LOAD DATA LOCAL INFILE` — far faster than the import wizard for 100K+ rows.
- Indexes created on JOIN keys (`order_id`, `seller_id`, `customer_id`) to make multi-table JOINs performant (fixed query timeouts).
- Dates imported as text, then converted to `DATETIME` — the dataset has empty date values (undelivered orders) that break direct `DATETIME` import. This "raw load first, transform later" pattern is standard practice.

---

## What I Take Away

Real analytical value isn't running a query — it's reading the result and asking "what does this mean, and what decision follows?" Each insight here ends in a concrete action, not just a number. I also flag data traps (the `customer_id` issue) and respect correlation-vs-causation limits rather than overselling patterns.

---

## Files

- `README.md` — this file (insights + charts)
- `queries.sql` — all three analysis queries
- `images/` — insight charts
