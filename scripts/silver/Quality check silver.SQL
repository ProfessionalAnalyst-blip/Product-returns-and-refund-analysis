
/*
===============================================================================
Script   : Bronze Layer Data Quality Validation
Purpose  : Perform data quality checks on the raw e-commerce dataset before
           transforming and loading records into the Silver layer.

Source   : bronze.returnstable

Scope    : Validate customer, order, product, seller, order-item, return,
           and refund data.

Checks   : Duplicate and NULL identifiers, invalid values, inconsistent text,
           missing information, date validation, and data type verification.

Note     : This script is for data validation and investigation. It does not
           modify or delete records in the Bronze layer.
===============================================================================
*/


-- ============================================================
-- 1. CUSTOMER DATA QUALITY CHECKS
-- ============================================================

-- Check customer ID occurrences and identify NULL IDs
SELECT
    customer_id,
    COUNT(*) AS total_records
FROM bronze.returnstable
GROUP BY customer_id
HAVING COUNT(*) <> 1
    OR customer_id IS NULL;

-- Identify the latest record for each customer
SELECT *
FROM (
    SELECT
        customer_id,
        signup_date,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY signup_date DESC
        ) AS RN
    FROM bronze.returnstable
) t
WHERE RN = 1;

-- Check distinct gender values
SELECT DISTINCT
    gender
FROM bronze.returnstable;

-- Check leading and trailing spaces in gender
SELECT
    gender
FROM bronze.returnstable
WHERE gender <> TRIM(gender);

-- Check invalid age values
SELECT
    age
FROM bronze.returnstable
WHERE age <= 0
    OR age > 120;

-- Check age NULLs and distribution
SELECT
    COUNT(*)              AS total_rows,
    COUNT(age)            AS non_null_ages,
    COUNT(*) - COUNT(age) AS null_ages,
    MIN(age)              AS min_age,
    MAX(age)              AS max_age
FROM bronze.returnstable;

-- Check distinct city values
SELECT DISTINCT
    city
FROM bronze.returnstable;

-- Check leading and trailing spaces in city
SELECT
    city
FROM bronze.returnstable
WHERE city <> TRIM(city);

-- Check distinct state values
SELECT DISTINCT
    state
FROM bronze.returnstable;

-- Check leading and trailing spaces in state
SELECT
    state
FROM bronze.returnstable
WHERE state <> TRIM(state);

-- Check distinct region values
SELECT DISTINCT
    region
FROM bronze.returnstable;

-- Check leading and trailing spaces in region
SELECT
    region
FROM bronze.returnstable
WHERE region <> TRIM(region);

-- Check distinct city tier values
SELECT DISTINCT
    city_tier
FROM bronze.returnstable;

-- Check leading and trailing spaces in city tier
SELECT
    city_tier
FROM bronze.returnstable
WHERE city_tier <> TRIM(city_tier);

-- Check distinct membership values
SELECT DISTINCT
    is_plus_member
FROM bronze.returnstable;

-- Check leading and trailing spaces in membership values
SELECT
    is_plus_member
FROM bronze.returnstable
WHERE is_plus_member <> TRIM(is_plus_member);


-- ============================================================
-- 2. ORDER DATA QUALITY CHECKS
-- ============================================================

-- Check order ID occurrences and identify NULL IDs
SELECT
    order_id,
    COUNT(*) AS total_records
FROM bronze.returnstable
GROUP BY order_id
HAVING COUNT(*) <> 1
    OR order_id IS NULL;

-- Identify one record per order using the earliest order date
SELECT *
FROM (
    SELECT
        order_id,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY order_datetime
        ) AS RN
    FROM bronze.returnstable
) t
WHERE RN = 1;

-- Validate order datetime values
SELECT
    order_datetime,
    ISDATE(order_datetime) AS is_valid_date
FROM bronze.returnstable;

-- Check invalid date sequences
SELECT
    order_datetime,
    shipped_datetime,
    delivered_datetime
FROM bronze.returnstable
WHERE order_datetime > shipped_datetime
    OR order_datetime > delivered_datetime;

-- Check missing order, shipping, and delivery dates
SELECT DISTINCT
    order_datetime,
    shipped_datetime,
    delivered_datetime
FROM bronze.returnstable
WHERE order_datetime IS NULL
    OR shipped_datetime IS NULL
    OR delivered_datetime IS NULL;

-- Check orders delivered without a shipping date
SELECT
    order_datetime,
    shipped_datetime,
    delivered_datetime,
    order_status
FROM bronze.returnstable
WHERE shipped_datetime IS NULL
    AND delivered_datetime IS NOT NULL;

-- Check sale event formatting
SELECT DISTINCT
    sale_event
FROM bronze.returnstable
WHERE TRIM(sale_event) <> sale_event;

-- Check device formatting
SELECT DISTINCT
    device
FROM bronze.returnstable
WHERE TRIM(device) <> device;

-- Check payment method formatting
SELECT DISTINCT
    payment_method
FROM bronze.returnstable
WHERE TRIM(payment_method) <> payment_method;

-- Check coupon formatting
SELECT DISTINCT
    coupon_used
FROM bronze.returnstable
WHERE TRIM(coupon_used) <> coupon_used;

-- Check missing coupon discounts
SELECT
    coupon_discount
FROM bronze.returnstable
WHERE coupon_discount IS NULL
    OR coupon_discount = ' ';

-- Check missing shipping fees
SELECT
    shipping_fee
FROM bronze.returnstable
WHERE shipping_fee IS NULL
    OR shipping_fee = ' ';

-- Check missing COD fees
SELECT
    cod_fee
FROM bronze.returnstable
WHERE cod_fee IS NULL
    OR cod_fee = ' ';

-- Check missing item counts
SELECT
    items_count
FROM bronze.returnstable
WHERE items_count IS NULL
    OR items_count = ' ';

-- Check missing order values
SELECT
    order_value
FROM bronze.returnstable
WHERE order_value IS NULL
    OR order_value = ' ';

-- Check missing payment amounts
SELECT
    amount_paid
FROM bronze.returnstable
WHERE amount_paid IS NULL
    OR amount_paid = ' ';

-- Check order status formatting and NULL values
SELECT DISTINCT
    order_status
FROM bronze.returnstable
WHERE TRIM(order_status) <> order_status
    OR order_status IS NULL;

-- Check cancellation reason formatting and NULL values
SELECT DISTINCT
    cancel_reason
FROM bronze.returnstable
WHERE TRIM(cancel_reason) <> cancel_reason
    OR cancel_reason IS NULL;


-- ============================================================
-- 3. PRODUCT DATA QUALITY CHECKS
-- ============================================================

-- Check product ID occurrences and identify NULL IDs
SELECT
    product_id,
    COUNT(*) AS total_records
FROM bronze.returnstable
GROUP BY product_id
HAVING COUNT(*) <> 1
    OR product_id IS NULL
ORDER BY total_records DESC;

-- Identify one record per product
SELECT *
FROM (
    SELECT
        product_id,
        category,
        sub_category,
        brand,
        ROW_NUMBER() OVER (
            PARTITION BY product_id
            ORDER BY product_id
        ) AS RN
    FROM bronze.returnstable
) t
WHERE RN = 1
ORDER BY product_id;

-- Check category formatting and NULL values
SELECT DISTINCT
    category
FROM bronze.returnstable
WHERE TRIM(category) <> category
    OR category IS NULL;

-- Check subcategory formatting and NULL values
SELECT DISTINCT
    sub_category
FROM bronze.returnstable
WHERE TRIM(sub_category) <> sub_category
    OR sub_category IS NULL;

-- Check brand formatting and NULL values
SELECT DISTINCT
    brand
FROM bronze.returnstable
WHERE TRIM(brand) <> brand
    OR brand IS NULL;

-- Check size-based classification formatting and NULL values
SELECT DISTINCT
    is_size_based
FROM bronze.returnstable
WHERE TRIM(is_size_based) <> is_size_based
    OR is_size_based IS NULL;

-- Check missing product average ratings
SELECT
    product_avg_rating
FROM bronze.returnstable
WHERE product_avg_rating IS NULL;

-- Check missing product rating counts
SELECT
    product_rating_count
FROM bronze.returnstable
WHERE product_rating_count IS NULL;


-- ============================================================
-- 4. SELLER DATA QUALITY CHECKS
-- ============================================================

-- Check seller ID occurrences and identify NULL IDs
SELECT
    seller_id,
    COUNT(*) AS total_records
FROM bronze.returnstable
GROUP BY seller_id
HAVING COUNT(*) <> 1
    OR seller_id IS NULL
ORDER BY total_records DESC;

-- Identify one record per seller
SELECT *
FROM (
    SELECT
        seller_id,
        seller_rating,
        fulfilled_by,
        ROW_NUMBER() OVER (
            PARTITION BY seller_id
            ORDER BY seller_id
        ) AS RN
    FROM bronze.returnstable
) t
WHERE RN = 1
ORDER BY seller_id;

-- Check missing seller ratings
SELECT
    seller_rating
FROM bronze.returnstable
WHERE seller_rating IS NULL;

-- Check fulfilment information formatting and NULL values
SELECT DISTINCT
    fulfilled_by
FROM bronze.returnstable
WHERE TRIM(fulfilled_by) <> fulfilled_by
    OR fulfilled_by IS NULL;


-- ============================================================
-- 5. ORDER ITEM DATA QUALITY CHECKS
-- ============================================================

-- Check duplicate and NULL order-item combinations
SELECT
    order_id,
    order_item_id,
    COUNT(*) AS total_records
FROM bronze.returnstable
GROUP BY
    order_id,
    order_item_id
HAVING COUNT(*) <> 1
    OR order_id IS NULL
    OR order_item_id IS NULL;

-- Check missing item pricing and discount values
SELECT
    quantity,
    mrp,
    discount_pct,
    selling_price,
    item_total
FROM bronze.returnstable
WHERE discount_pct IS NULL
    OR mrp IS NULL
    OR selling_price IS NULL
    OR item_total IS NULL;

-- Check courier partner formatting and NULL values
SELECT DISTINCT
    courier_partner
FROM bronze.returnstable
WHERE TRIM(courier_partner) <> courier_partner
    OR courier_partner IS NULL;

-- Check missing delivery information
SELECT
    promised_delivery_days,
    actual_delivery_days,
    is_late_delivery,
    order_status
FROM bronze.returnstable
WHERE actual_delivery_days IS NULL
    OR promised_delivery_days IS NULL
    OR is_late_delivery IS NULL;

-- Check item status formatting and NULL values
SELECT DISTINCT
    item_status
FROM bronze.returnstable
WHERE TRIM(item_status) <> item_status
    OR item_status IS NULL;

-- Check return flag formatting and NULL values
SELECT DISTINCT
    is_returned
FROM bronze.returnstable
WHERE TRIM(is_returned) <> is_returned
    OR is_returned IS NULL;

-- Check distinct review rating values
SELECT DISTINCT
    review_rating
FROM bronze.returnstable;


-- ============================================================
-- 6. RETURN DATA QUALITY CHECKS
-- ============================================================

-- Check return ID occurrences and identify NULL IDs
SELECT
    return_id,
    COUNT(*) AS total_records
FROM bronze.returnstable
GROUP BY return_id
HAVING COUNT(*) <> 1
    OR return_id IS NULL;

-- Verify return requested date data type in the Silver layer
SELECT
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'silver'
    AND TABLE_NAME = 'returns'
    AND COLUMN_NAME = 'return_requested_date';


-- ============================================================
-- 7. REFUND DATA QUALITY CHECKS
-- ============================================================

-- Check refund mode formatting and NULL values
SELECT DISTINCT
    refund_mode
FROM bronze.returnstable
WHERE TRIM(refund_mode) <> refund_mode
    OR refund_mode IS NULL;
