
/*
===============================================================================
Purpose:
    Create Gold Layer fact and dimension views for an e-commerce returns
    and refunds analysis project.

    Fact views provide measurable business events related to order items,
    returns, refunds, and orders. Dimension views provide descriptive
    attributes for customers, products, sellers, and orders.

    These views transform the cleaned Silver Layer tables into a structure
    suitable for analytical queries and Power BI reporting.

Source:
    Silver Layer tables

Target:
    Gold Layer views
===============================================================================
*/


-- 1. Fact: Order Items
-- Grain: One row per order item.
DROP VIEW IF EXISTS gold.facts_order_items;
GO

CREATE VIEW gold.facts_order_items AS
SELECT
    oi.order_id,
    oi.order_item_id,
    o.customer_id,
    oi.product_id,
    oi.seller_id,
    oi.quantity,
    o.order_datetime,
    o.shipped_datetime,
    o.delivered_datetime,
    oi.mrp,
    oi.discount_pct,
    oi.selling_price,
    oi.item_total,
    oi.promised_delivery_days,
    oi.actual_delivery_days,
    oi.is_late_delivery,
    oi.item_status,
    oi.is_returned
FROM silver.order_items AS oi
-- LEFT JOIN preserves order items even if their order record is missing.
LEFT JOIN silver.orders AS o
    ON oi.order_id = o.order_id;
GO


-- 2. Fact: Returns
-- Grain: One row per return record.
DROP VIEW IF EXISTS gold.facts_returns;
GO

CREATE VIEW gold.facts_returns AS
SELECT
    re.return_id,
    re.order_id,
    re.order_item_id,
    oi.product_id,
    oi.seller_id,
    o.customer_id,
    re.return_requested_date,
    re.days_to_return,
    re.return_reason,
    re.return_status
FROM silver.returns AS re
-- Match using the composite order-item key because order_item_id
-- can repeat across different orders.
LEFT JOIN silver.order_items AS oi
    ON  re.order_id      = oi.order_id
    AND re.order_item_id = oi.order_item_id
LEFT JOIN silver.orders AS o
    ON re.order_id = o.order_id;
GO


-- 3. Fact: Refunds
-- Grain: One row per return record, assuming one refund record per return.
DROP VIEW IF EXISTS gold.facts_refunds;
GO

CREATE VIEW gold.facts_refunds AS
SELECT
    rf.return_id,
    re.order_id,
    re.order_item_id,
    oi.seller_id,
    rf.refund_mode,
    rf.refund_amount,
    rf.refund_days
FROM silver.returns AS re
-- LEFT JOIN retains returns even when no matching refund record exists.
LEFT JOIN silver.refunds AS rf
    ON re.return_id = rf.return_id
LEFT JOIN silver.order_items AS oi
    ON  re.order_id      = oi.order_id
    AND re.order_item_id = oi.order_item_id;
GO


-- 4. Fact: Orders
-- Grain: One row per order.
DROP VIEW IF EXISTS gold.fact_orders;
GO

CREATE VIEW gold.fact_orders AS
SELECT
    order_id,
    customer_id,
    order_datetime,
    shipped_datetime,
    delivered_datetime,
    coupon_discount,
    shipping_fee,
    cod_fee,
    items_count,
    order_value,
    amount_paid
FROM silver.orders;
GO


-- 5. Dimension: Orders
-- Grain: One row per order.
DROP VIEW IF EXISTS gold.dim_orders;
GO

CREATE VIEW gold.dim_orders AS
SELECT
    order_id,
    sale_event,
    device,
    payment_method,
    coupon_used,
    order_status,
    cancel_reason
FROM silver.orders;
GO


-- 6. Dimension: Customers
-- Grain: One row per customer.
DROP VIEW IF EXISTS gold.dim_customers;
GO

CREATE VIEW gold.dim_customers AS
SELECT
    customer_id,
    gender,
    age,
    city,
    state,
    region,
    city_tier,
    signup_date,
    is_plus_member
FROM silver.customers;
GO


-- 7. Dimension: Products
-- Grain: One row per product.
DROP VIEW IF EXISTS gold.dim_products;
GO

CREATE VIEW gold.dim_products AS
SELECT
    product_id,
    category,
    sub_category,
    brand,
    is_size_based,
    product_avg_rating,
    product_rating_count
FROM silver.products;
GO


-- 8. Dimension: Sellers
-- Grain: One row per seller.
DROP VIEW IF EXISTS gold.dim_sellers;
GO

CREATE VIEW gold.dim_sellers AS
SELECT
    seller_id,
    seller_rating,
    fulfilled_by
FROM silver.sellers;
GO

