DROP TABLE IF EXISTS supply_chain_orders;

CREATE TABLE supply_chain_orders (
    payment_type TEXT,
    days_for_shipping_real INT,
    days_for_shipment_scheduled INT,
    benefit_per_order NUMERIC,
    sales_per_customer NUMERIC,
    delivery_status TEXT,
    late_delivery_risk INT,
    category_id INT,
    category_name TEXT,
    customer_city TEXT,
    customer_country TEXT,
    customer_fname TEXT,
    customer_id INT,
    customer_lname TEXT,
    customer_segment TEXT,
    customer_state TEXT,
    customer_street TEXT,
    customer_zipcode TEXT,
    department_id INT,
    department_name TEXT,
    latitude NUMERIC,
    longitude NUMERIC,
    market TEXT,
    order_city TEXT,
    order_country TEXT,
    order_customer_id INT,
    order_date TIMESTAMP,
    order_id INT,
    order_item_cardprod_id INT,
    order_item_discount NUMERIC,
    order_item_discount_rate NUMERIC,
    order_item_id INT,
    order_item_product_price NUMERIC,
    order_item_profit_ratio NUMERIC,
    order_item_quantity INT,
    sales NUMERIC,
    order_item_total NUMERIC,
    order_profit_per_order NUMERIC,
    order_region TEXT,
    order_state TEXT,
    order_status TEXT,
    product_card_id INT,
    product_category_id INT,
    product_name TEXT,
    product_price NUMERIC,
    product_status INT,
    shipping_date TIMESTAMP,
    shipping_mode TEXT,
    order_year INT,
    order_month INT,
    order_year_month TEXT,
    shipping_variance INT,
    profit_margin_pct NUMERIC,
    is_loss_order INT
);


SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders,
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date
FROM supply_chain_orders;

-- Executive KPI Baseline
SELECT
    COUNT(*) AS total_line_items,
    COUNT(DISTINCT order_id) AS unique_orders,
    ROUND(SUM(sales)::NUMERIC, 2) AS total_sales,
    ROUND(SUM(benefit_per_order)::NUMERIC, 2) AS net_profit,
    ROUND((100.0 * SUM(late_delivery_risk) / COUNT(*))::NUMERIC, 2) AS late_delivery_rate_pct,
    ROUND((100.0 * SUM(is_loss_order) / COUNT(*))::NUMERIC, 2) AS loss_order_rate_pct,
    ROUND(SUM(CASE WHEN benefit_per_order < 0 THEN benefit_per_order ELSE 0 END)::NUMERIC, 2) AS total_financial_leakage
FROM supply_chain_orders;

-- Performance by Shipping Mode + Share of Late Shipments
SELECT
    shipping_mode,
    COUNT(*) AS total_shipments,
    SUM(late_delivery_risk) AS late_shipments,
    ROUND((100.0 * SUM(late_delivery_risk) / COUNT(*))::NUMERIC, 2) AS late_rate_pct,
    ROUND((100.0 * (COUNT(*) - SUM(late_delivery_risk)) / COUNT(*))::NUMERIC, 2) AS otd_rate_pct,
    ROUND(AVG(days_for_shipment_scheduled)::NUMERIC, 2) AS avg_scheduled_days,
    ROUND(AVG(days_for_shipping_real)::NUMERIC, 2) AS avg_real_days,
    ROUND(AVG(shipping_variance)::NUMERIC, 2) AS avg_variance_days,
    ROUND((100.0 * SUM(late_delivery_risk) / SUM(SUM(late_delivery_risk)) OVER ())::NUMERIC, 2) AS pct_of_all_late_orders
FROM supply_chain_orders
GROUP BY shipping_mode
ORDER BY late_rate_pct DESC;

-- Worst Regions Ranked Inside Each Global Market
WITH region_sla AS (
    SELECT
        market,
        order_region,
        COUNT(*) AS total_orders,
        ROUND((100.0 * SUM(late_delivery_risk) / COUNT(*))::NUMERIC, 2) AS late_rate_pct,
        ROUND(AVG(shipping_variance)::NUMERIC, 2) AS avg_variance_days
    FROM supply_chain_orders
    GROUP BY market, order_region
),
ranked_regions AS (
    SELECT
        *,
        RANK() OVER (PARTITION BY market ORDER BY late_rate_pct DESC, avg_variance_days DESC) AS market_delay_rank
    FROM region_sla
)
SELECT
    market,
    order_region,
    total_orders,
    late_rate_pct,
    avg_variance_days,
    market_delay_rank
FROM ranked_regions
WHERE market_delay_rank <= 3
ORDER BY market, market_delay_rank;


-- Top 10 Product Categories Driving Negative Profit
WITH category_financials AS (
    SELECT
        category_name,
        COUNT(*) AS total_items,
        SUM(is_loss_order) AS loss_items,
        ROUND(SUM(sales)::NUMERIC, 2) AS total_sales,
        ROUND(SUM(benefit_per_order)::NUMERIC, 2) AS net_profit,
        ROUND(SUM(CASE WHEN benefit_per_order < 0 THEN benefit_per_order ELSE 0 END)::NUMERIC, 2) AS total_loss
    FROM supply_chain_orders
    GROUP BY category_name
)
SELECT
    category_name,
    total_items,
    loss_items,
    ROUND((100.0 * loss_items / total_items)::NUMERIC, 2) AS loss_rate_pct,
    total_sales,
    net_profit,
    total_loss
FROM category_financials
ORDER BY total_loss ASC
LIMIT 10;


-- Discount Tier Impact on Profitability
SELECT
    CASE
        WHEN order_item_discount_rate = 0 THEN '0% (No Discount)'
        WHEN order_item_discount_rate <= 0.10 THEN '1% - 10%'
        WHEN order_item_discount_rate <= 0.20 THEN '11% - 20%'
        ELSE '21%+'
    END AS discount_tier,
    COUNT(*) AS total_items,
    SUM(is_loss_order) AS loss_items,
    ROUND((100.0 * SUM(is_loss_order) / COUNT(*))::NUMERIC, 2) AS loss_rate_pct,
    ROUND(AVG(benefit_per_order)::NUMERIC, 2) AS avg_profit_per_order,
    ROUND(AVG(profit_margin_pct)::NUMERIC, 2) AS avg_margin_pct,
    ROUND(SUM(benefit_per_order)::NUMERIC, 2) AS total_net_profit
FROM supply_chain_orders
GROUP BY 1
ORDER BY 1;


-- Customer Segment Profitability & Loss Share
SELECT
    customer_segment,
    COUNT(*) AS total_items,
    ROUND(SUM(sales)::NUMERIC, 2) AS total_sales,
    ROUND(SUM(benefit_per_order)::NUMERIC, 2) AS net_profit,
    ROUND(AVG(profit_margin_pct)::NUMERIC, 2) AS avg_margin_pct,
    ROUND(SUM(CASE WHEN benefit_per_order < 0 THEN benefit_per_order ELSE 0 END)::NUMERIC, 2) AS total_loss,
    ROUND((100.0 * SUM(is_loss_order) / COUNT(*))::NUMERIC, 2) AS loss_rate_pct
FROM supply_chain_orders
GROUP BY customer_segment
ORDER BY total_loss ASC;


-- Are High-Value Orders More Likely to Be Late?
SELECT
    CASE
        WHEN sales < 100 THEN '1. Low (< $100)'
        WHEN sales < 250 THEN '2. Medium ($100 - $249)'
        WHEN sales < 500 THEN '3. High ($250 - $499)'
        ELSE '4. Premium ($500+)'
    END AS order_value_tier,
    COUNT(*) AS total_items,
    ROUND((100.0 * SUM(late_delivery_risk) / COUNT(*))::NUMERIC, 2) AS late_rate_pct,
    ROUND(AVG(shipping_variance)::NUMERIC, 2) AS avg_variance_days,
    ROUND(AVG(benefit_per_order)::NUMERIC, 2) AS avg_profit,
    ROUND((100.0 * SUM(is_loss_order) / COUNT(*))::NUMERIC, 2) AS loss_rate_pct
FROM supply_chain_orders
GROUP BY 1
ORDER BY 1;


-- Cancellations & Suspected Fraud by Market & Payment Type
SELECT
    market,
    payment_type,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_status = 'CANCELED' THEN 1 ELSE 0 END) AS canceled_orders,
    SUM(CASE WHEN order_status = 'SUSPECTED_FRAUD' THEN 1 ELSE 0 END) AS fraud_orders,
    ROUND((100.0 * SUM(CASE WHEN order_status IN ('CANCELED', 'SUSPECTED_FRAUD') THEN 1 ELSE 0 END) / COUNT(*))::NUMERIC, 2) AS risk_rate_pct,
    ROUND(SUM(CASE WHEN order_status IN ('CANCELED', 'SUSPECTED_FRAUD') THEN sales ELSE 0 END)::NUMERIC, 2) AS revenue_at_risk
FROM supply_chain_orders
GROUP BY market, payment_type
HAVING SUM(CASE WHEN order_status IN ('CANCELED', 'SUSPECTED_FRAUD') THEN 1 ELSE 0 END) > 0
ORDER BY revenue_at_risk DESC
LIMIT 15;


-- Monthly Performance Trend with Cumulative Running Profit
WITH monthly_stats AS (
    SELECT
        order_year_month,
        COUNT(*) AS total_items,
        ROUND(SUM(sales)::NUMERIC, 2) AS monthly_sales,
        ROUND(SUM(benefit_per_order)::NUMERIC, 2) AS monthly_profit,
        ROUND((100.0 * SUM(late_delivery_risk) / COUNT(*))::NUMERIC, 2) AS late_rate_pct
    FROM supply_chain_orders
    GROUP BY order_year_month
)
SELECT
    order_year_month,
    total_items,
    monthly_sales,
    monthly_profit,
    SUM(monthly_profit) OVER (ORDER BY order_year_month) AS cumulative_profit,
    late_rate_pct
FROM monthly_stats
ORDER BY order_year_month;


