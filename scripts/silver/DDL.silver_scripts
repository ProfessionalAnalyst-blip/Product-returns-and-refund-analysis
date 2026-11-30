
/*
    PURPOSE:
    Create the Silver-layer relational database schema for an
    e-commerce analytics project.

    The schema separates customer, order, product, seller,
    order item, return, refund, and review information into
    related tables.

    Primary keys enforce record uniqueness, while foreign keys
    maintain referential integrity between related entities.
*/

-- CREATE SILVER SCHEMA

IF NOT EXISTS (
    SELECT 1
    FROM sys.schemas
    WHERE name = 'silver'
)
    EXEC('CREATE SCHEMA silver');

-- ==========================================
-- Create Customers Table
-- ==========================================


IF OBJECT_ID ('silver.customers', 'U') IS NOT NULL
    DROP TABLE silver.customers;

CREATE TABLE silver.customers
(
    customer_id       NVARCHAR(50),
    gender            NVARCHAR(20),
    age               INT,
    city              NVARCHAR(60),
    state             NVARCHAR(60),
    region            NVARCHAR(50),
    city_tier         NVARCHAR(20),
    signup_date       DATE,
    is_plus_member    BIT,

    CONSTRAINT PK_customers
    PRIMARY KEY (customer_id)
);


-- ==========================================
-- Create Orders Table
-- ==========================================

IF OBJECT_ID ('silver.orders', 'U') IS NOT NULL
    DROP TABLE silver.orders;

CREATE TABLE silver.orders
(
    order_id                 NVARCHAR(50),
    customer_id              NVARCHAR(50),
    order_datetime           DATETIME2(0),
    shipped_datetime         DATETIME2(0),
    delivered_datetime       DATETIME2(0),
    sale_event               NVARCHAR(80),
    device                   NVARCHAR(50),
    payment_method           NVARCHAR(50),
    coupon_used              NVARCHAR(50),
    coupon_discount          DECIMAL(12,2),
    shipping_fee             DECIMAL(12,2),
    cod_fee                  DECIMAL(12,2),
    items_count              INT,
    order_value              DECIMAL(12,2),
    amount_paid              DECIMAL(12,2),
    order_status             NVARCHAR(50),
    cancel_reason            NVARCHAR(100),

    CONSTRAINT PK_orders
    PRIMARY KEY (order_id)

);


-- ==========================================
-- Create Products Table
-- ==========================================

IF OBJECT_ID ('silver.products', 'U') IS NOT NULL
    DROP TABLE silver.products;

CREATE TABLE silver.products
(
    product_id             NVARCHAR(50),
    category               NVARCHAR(50),
    sub_category           NVARCHAR(50),
    brand                  NVARCHAR(50),
    is_size_based          BIT,
    product_avg_rating     DECIMAL(4,2),
    product_rating_count   INT,

    CONSTRAINT PK_products
    PRIMARY KEY (product_id)
);


-- ==========================================
-- Create Sellers Table
-- ==========================================

IF OBJECT_ID ('silver.sellers', 'U') IS NOT NULL
    DROP TABLE silver.sellers;

CREATE TABLE silver.sellers
(
    seller_id       NVARCHAR(50),
    seller_rating   DECIMAL(4,2),
    fulfilled_by    NVARCHAR(50),

    CONSTRAINT PK_sellers
    PRIMARY KEY (seller_id)
);


-- ==========================================
-- Create Order Items Table
-- ==========================================

IF OBJECT_ID ('silver.order_items', 'U') IS NOT NULL
    DROP TABLE silver.order_items;

CREATE TABLE silver.order_items
(
    order_id                 NVARCHAR(50),
    order_item_id            NVARCHAR(50),
    product_id               NVARCHAR(50),
    seller_id                NVARCHAR(50),
    quantity                 INT,
    mrp                      DECIMAL(12,2),
    discount_pct             DECIMAL(6,2),
    selling_price            DECIMAL(12,2),
    item_total               DECIMAL(12,2),
    courier_partner          NVARCHAR(60),
    promised_delivery_days   INT,
    actual_delivery_days     INT,
    is_late_delivery         BIT,
    item_status              NVARCHAR(50),
    is_returned              BIT,
    review_rating            DECIMAL(3,2)

    CONSTRAINT PK_order_items
    PRIMARY KEY (order_id, order_item_id)

);


-- ==========================================
-- Create Returns Table
-- ==========================================

IF OBJECT_ID ('silver.returns', 'U') IS NOT NULL
    DROP TABLE silver.returns;

CREATE TABLE silver.returns
(
    return_id              NVARCHAR(50),
    order_id               NVARCHAR(50),
    order_item_id          NVARCHAR(50),
    return_requested_date  DATE,
    days_to_return         INT,
    return_reason          NVARCHAR(50),
    return_status          NVARCHAR(50),

    CONSTRAINT PK_returns
    PRIMARY KEY (return_id)

);


-- ==========================================
-- Create Refunds Table
-- ==========================================

IF OBJECT_ID ('silver.refunds', 'U') IS NOT NULL
    DROP TABLE silver.refunds;

CREATE TABLE silver.refunds
(
    return_id       NVARCHAR(50),
    refund_mode     NVARCHAR(50),
    refund_amount   DECIMAL(12,2),
    refund_days     INT,

    CONSTRAINT PK_refunds
    PRIMARY KEY (return_id)

);

