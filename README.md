# DataCo Global — Supply Chain Delay & Profitability Audit

An end-to-end supply chain and Order-to-Cash audit of **DataCo Global** built with **Python**, **PostgreSQL**, and **Power BI**.

On the surface, DataCo looks healthy: **$36.78M in sales** and **$3.97M in net profit (10.78% margin)** across **65,752 unique orders (180,519 line items)**. Once I dug past the top-line totals, two structural issues stood out—**54.83%** of shipments miss their promised delivery window, and **-$3.88M** in negative-profit orders wipes out nearly half (**49.4%**) of the **$7.85M** earned on profitable items.

---

## Business Questions Investigated

1. **SLA Bottlenecks:** Which shipping modes and regions have the highest late delivery rates and worst shipping variance?
2. **Financial Leakage:** Are negative-profit orders driven by heavy discounting, or by specific product categories?
3. **Delay vs. Profit Link:** Do faster shipping tiers earn higher margins, or are they over-promising timelines they cannot meet?
4. **Operational & Payment Risk:** Where are order cancellations and suspected fraud concentrated?

---

## Key Findings

### 1. Express Shipping Tiers Fail Most Customers
Faster, higher-tier shipping modes are the least reliable, while Standard Class is the most dependable:

| Shipping Mode | Unique Orders | Scheduled Days | Actual Days | Avg Delay | OTD % | Late Risk % | Profit Margin |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **First Class** | 10,079 | 1.00 | 2.00 | +1.00 | 4.68% | 95.32% | 11.33% |
| **Second Class** | 12,778 | 2.00 | 3.99 | +1.99 | 23.37% | 76.63% | 10.50% |
| **Same Day** | 3,571 | 0.00 | 0.48 | +0.48 | 54.26% | 45.74% | 10.45% |
| **Standard Class** | 39,324 | 4.00 | 4.00 | 0.00 | 61.93% | 38.07% | 10.76% |
| **Overall** | **65,752** | — | — | **+0.57** | **45.17%** | **54.83%** | **10.78%** |

- **Second Class averages 3.99 actual days**—virtually identical to Standard Class (4.00 days)—while promising 2-day delivery.
- Profit margins stay flat (~10.5%–11.3%) across all four tiers, meaning DataCo damages customer trust on express tiers without earning a margin premium.
- Across full years (2015–2017), late delivery rates remained flat at **54.54%–55.02%**, pointing to a permanent SLA/routing defect rather than seasonal spikes.

### 2. Discounts Are Not Causing the -$3.88M Loss
Bucketing discount rates in SQL (`0%`, `1%–10%`, `11%–20%`, `21%+`) disproved the assumption that heavy discounting drives negative-profit orders: the loss rate stays flat at **~18.7%** across every discount tier and across all five global markets (`18.58%–18.92%`).

Instead, losses cluster in bulky outdoor and sports categories—led by **Fishing**, **Cleats**, **Camping & Hiking**, **Cardio Equipment**, and **Water Sports**—pointing to unit cost and freight pricing gaps rather than promotional discounts.

### 3. 100% of Cancellations & Suspected Fraud Occur on `TRANSFER`
Out of 180,519 line items, **7,754** are `CANCELED` or `SUSPECTED_FRAUD`, putting **$1,570,305.36 ($1.57M)** in revenue at risk (nearly 40% as large as total net profit).

- **100%** of these risk items originate on the **`TRANSFER`** payment channel—`DEBIT`, `CASH`, and `PAYMENT` show zero fraud/cancellation exposure.
- **Europe ($467,025.36)** and **LATAM ($453,283.08)** together represent **58.6%** of total revenue at risk.

---

## Python EDA Visual Overview

<img src="dataco_eda_overview(visual%20images).png" alt="DataCo Python EDA Overview" width="100%">

For the full 3-page Power BI visual walkthrough, see **`DataCO Dashboard(PDF).pdf`** (or open **`DataCo Dashboard.pbix`** in Power BI Desktop).

---

## Recommendations

1. **Reset Checkout SLAs & Consolidate Second Class:** Update First Class checkout promises from 1 day to 2 days to match carrier reality, and merge Second Class (3.99d actual) into Standard Class unless express carrier SLAs are renegotiated.
2. **Audit Unit Economics on Top Loss Categories (Do Not Cut Discounts):** Review supplier costs, packaging weight, and freight floors for Fishing, Cleats, and Camping & Hiking instead of cutting promotional discounts.
3. **Price Express Tiers to Margin:** Charge express surcharges only on carrier-guaranteed lanes so faster delivery lifts margin above the ~10.8% baseline.
4. **Add Pre-Dispatch Settlement Holds on `TRANSFER` Orders:** Require bank settlement or automated verification before warehouse dispatch on `TRANSFER` orders—starting in Europe and LATAM—to protect $1.57M without adding checkout friction to other payment methods.

---

## Tools & Data Hygiene Notes

- **Python (`pandas`, `matplotlib`, `seaborn`):** Handled `latin1` encoding for international city names, standardized columns to `snake_case`, dropped masked PII/null columns (`customer_email`, `customer_password`, `product_description`, `order_zipcode`) plus zero-variance `product_status`, and engineered `shipping_variance`, `profit_margin_pct`, and `is_loss_order`.
- **PostgreSQL (pgAdmin 4):** Imported the cleaned 180,519-row dataset via PSQL `\copy` and ran 9 audit queries using CTEs, conditional aggregation (`CASE WHEN`), and window functions (`RANK() OVER`, `% of total`, and cumulative running profit).
- **Power BI Desktop:** Built 14 weighted DAX measures (`DIVIDE()` for true weighted margin, `DISTINCTCOUNT()` for order grain vs. `COUNTROWS()` for line-item grain) across three pages (*Executive Summary*, *Shipping & SLA Deep-Dive*, and *Profitability*). Excluded Jan-only 2018 (`$0.33M`) from the annual trend visual to avoid a misleading revenue drop.

---

## Repository Contents

- `DataCo_Supply_Chain_Audit(Python code).ipynb` — Python data cleaning, feature engineering, and initial EDA notebook.
- `Sql Queries DataCo.sql` — Table schema and 9 PostgreSQL business audit queries.
- `DataCo Dashboard.pbix` — 3-page interactive Power BI Desktop dashboard.
- `DataCO Dashboard(PDF).pdf` — Static 3-page PDF export of the Power BI dashboard for quick viewing.
- `DataCo_Executive_Business_Case_Study.pptx` — 12-slide Business Analyst case study presentation.
- `dataco_eda_overview(visual images).png` — 4-panel Python EDA chart summary.
- **Source Dataset:** [DataCo Smart Supply Chain for Big Data Analysis (Kaggle)](https://www.kaggle.com/datasets/shashwatwork/dataco-smart-supply-chain-for-big-data-analysis) *(raw `archive(messy data DataCo).zip` and cleaned `dataco_cleaned(python cleand sheet csv).csv` are omitted if above GitHub's 25MB upload limit).*

**Author:** Chandrakesh Sharma | Business Analyst
