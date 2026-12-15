# DataCo Global — Supply Chain Delay & Profitability Audit

An end-to-end supply chain and Order-to-Cash audit of **DataCo Global** using **Python**, **PostgreSQL**, and **Power BI**.

On the surface, DataCo looks healthy: **$36.78M in sales** and **$3.97M in net profit (10.78% margin)** across **65,752 unique orders (180,519 line items)**. Once I dug past the top-line totals, however, two structural issues stood out—**54.83%** of shipments miss their promised delivery window, and **-$3.88M** in negative-profit orders wipes out nearly half (**49.4%**) of the **$7.85M** earned on profitable items.

---

## Business Questions Investigated

1. **SLA Bottlenecks:** Which shipping modes and regions have the highest late delivery rates and worst shipping variance?
2. **Financial Leakage:** Are negative-profit orders driven by heavy discounting, or by specific product categories?
3. **Delay vs. Profit Link:** Do faster shipping tiers earn higher margins, or are they over-promising timelines they cannot meet?
4. **Operational & Payment Risk:** Where are order cancellations and suspected fraud concentrated?

---

## Key Findings

### 1. Express Shipping Tiers Fail Most Customers
The most unexpected pattern in the data is that faster, higher-tier shipping modes are the least reliable, while Standard Class is the most dependable:

| Shipping Mode | Unique Orders | Scheduled Days | Actual Days | Avg Delay | OTD % | Late Risk % | Profit Margin |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **First Class** | 10,079 | 1.00 | 2.00 | +1.00 | 4.68% | 95.32% | 11.33% |
| **Second Class** | 12,778 | 2.00 | 3.99 | +1.99 | 23.37% | 76.63% | 10.50% |
| **Same Day** | 3,571 | 0.00 | 0.48 | +0.48 | 54.26% | 45.74% | 10.45% |
| **Standard Class** | 39,324 | 4.00 | 4.00 | 0.00 | 61.93% | 38.07% | 10.76% |
| **Overall** | **65,752** | — | — | **+0.57** | **45.17%** | **54.83%** | **10.78%** |

- **Second Class takes 3.99 days on average**—essentially the same speed as Standard Class (4.00 days)—while promising 2-day delivery.
- Profit margins stay flat (~10.5%–11.3%) across all four tiers, so DataCo absorbs heavy customer-trust damage with no margin premium in return.
- Across full years (2015–2017), late delivery rates remained stuck at **54.5%–55.0%** while annual revenue plateaued around ~$12M, pointing to a structural routing/SLA-setting problem rather than seasonal spikes.

### 2. Discounts Are Not Causing the -$3.88M Loss
I expected heavy discounts to explain the **18.71%** negative-profit item rate. Bucketing discount rates in SQL (`0%`, `1%–10%`, `11%–20%`, `21%+`) showed the opposite: the loss rate stays flat at **~18.7% across every discount tier** and across all five global markets (`18.58%–18.92%`).

Instead, losses cluster in bulky outdoor and sports categories—led by **Fishing**, **Cleats**, **Camping & Hiking**, **Cardio Equipment**, and **Water Sports**—pointing to unit cost and freight pricing gaps rather than over-discounting.

### 3. 100% of Cancellations & Suspected Fraud Occur on `TRANSFER`
Out of 180,519 line items, **7,754** are marked `CANCELED` or `SUSPECTED_FRAUD`, putting **$1,570,305.36 ($1.57M)** in revenue at risk (nearly 40% as large as total net profit).

- **Every single one (100%)** of these risk items comes from the **`TRANSFER`** payment channel—`DEBIT`, `CASH`, and `PAYMENT` show zero fraud/cancellation exposure.
- **Europe ($467,025.36)** and **LATAM ($453,283.08)** together account for **58.6%** of total revenue at risk.

---

## Recommendations

1. **Reset Checkout SLAs & Consolidate Second Class:** Update First Class checkout promises from 1 day to 2 days to match actual carrier performance, and merge Second Class (3.99d actual) into Standard Class unless express carrier SLAs are renegotiated.
2. **Audit Unit Economics on Top Loss Categories (Do Not Cut Discounts):** Review supplier costs, packaging weight, and freight floors for Fishing, Cleats, and Camping & Hiking instead of pulling back promotional discounts.
3. **Price Express Tiers to Margin:** Charge express surcharges only on carrier-guaranteed lanes so faster delivery lifts margin above the ~10.8% baseline.
4. **Add Pre-Dispatch Settlement Holds on `TRANSFER` Orders:** Require bank settlement or automated verification before warehouse dispatch on `TRANSFER` orders—starting in Europe and LATAM—to protect $1.57M without adding checkout friction to other payment methods.

---

## Tools & Data Hygiene Notes

- **Python (`pandas`, `matplotlib`, `seaborn`):** Handled `latin1` encoding for international city names, standardized column names to `snake_case`, dropped masked PII/null columns (`customer_email`, `customer_password`, `product_description`, `order_zipcode`) plus zero-variance `product_status`, and engineered `shipping_variance`, `profit_margin_pct`, and `is_loss_order`.
- **PostgreSQL (pgAdmin 4):** Imported the cleaned 180,519-row dataset via PSQL `\copy` and ran 9 audit queries using CTEs, conditional aggregation (`CASE WHEN`), and window functions (`RANK() OVER`, `% of total`, and cumulative running profit).
- **Power BI Desktop:** Built 14 weighted DAX measures (`DIVIDE()` for true weighted profit margin, `DISTINCTCOUNT()` for order grain vs. `COUNTROWS()` for line-item grain) across three pages: *Executive Summary*, *Shipping & SLA Deep-Dive*, and *Profitability*. Excluded Jan-only 2018 (`$0.33M`) from the annual trend visual to avoid a misleading revenue drop.

---

## Dashboard Previews

*(Replace the filenames below with your uploaded PNG names)*

- **Page 1 — Executive Summary:** `executive_summary.png`
- **Page 2 — Shipping & SLA Deep-Dive:** `sla_deep_dive.png`
- **Page 3 — Profitability & Risk:** `profitability_risk.png`

---

## Dataset & Repository Contents

- **Source Data:** [DataCo Smart Supply Chain for Big Data Analysis (Kaggle)](https://www.kaggle.com/datasets/shashwatwork/dataco-smart-supply-chain-for-big-data-analysis) — raw CSV files are omitted due to GitHub's 25MB file size limit.
- `dataco_cleaning_eda.ipynb` — Python data cleaning, feature engineering, and initial EDA.
- `dataco_audit_queries.sql` — 9 PostgreSQL business audit queries.
- `DataCo_Dashboard.pbix` — 3-page interactive Power BI dashboard.
- `DataCo_Executive_Business_Case_Study.pptx` — 12-slide Business Analyst case study deck.

**Author:** Chandrakesh Sharma | Business Analyst
