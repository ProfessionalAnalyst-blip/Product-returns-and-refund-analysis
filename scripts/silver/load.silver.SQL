
/*
===============================================================================
Procedure: silver.load_layer
Purpose  : Loads and transforms raw e-commerce data from the Bronze layer
           into separate Silver tables.

           The procedure separates customer, order, product, seller,
           order item, return, and refund information. It also removes
           duplicate entity records, handles selected NULL values,
           and converts numeric fields into appropriate data types.

Source   : bronze.returnstable
Target   : silver.customers, silver.orders, silver.products,
           silver.sellers, silver.order_items, silver.returns,
           silver.refunds

Note     : Existing Silver data is truncated before each table is reloaded.
===============================================================================
*/

CREATE OR ALTER PROCEDURE silver.load_layer
AS
BEGIN

    -- ==========================================
    -- Load Silver Customers
    -- ==========================================

    TRUNCATE TABLE silver.customers;

    INSERT INTO silver.customers (
        customer_id,
        gender,
        age,
        city,
        state,
        region,
        city_tier,
        signup_date,
        is_plus_member
    )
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
    FROM (
        SELECT
            customer_id,
            gender,
            age,
            city,
            state,
            region,
            city_tier,
            signup_date,
            is_plus_member,
            -- Keep the latest customer record based on signup date.
            ROW_NUMBER() OVER (
                PARTITION BY customer_id
                ORDER BY signup_date DESC
            ) AS RN
        FROM bronze.returnstable
    ) t
    WHERE RN = 1;


    -- ==========================================
    -- Load Silver Orders
    -- ==========================================

    TRUNCATE TABLE silver.orders;

    INSERT INTO silver.orders (
        order_id,
        customer_id,
        order_datetime,
        shipped_datetime,
        delivered_datetime,
        sale_event,
        device,
        payment_method,
        coupon_used,
        coupon_discount,
        shipping_fee,
        cod_fee,
        items_count,
        order_value,
        amount_paid,
        order_status,
        cancel_reason
    )
    SELECT
        order_id,
        customer_id,
        order_datetime,
        shipped_datetime,
        delivered_datetime,
        sale_event,
        device,
        payment_method,
        coupon_used,
        coupon_discount,
        shipping_fee,
        cod_fee,
        items_count,
        order_value,
        amount_paid,
        order_status,
        cancel_reason
    FROM (
        SELECT
            order_id,
            customer_id,
            order_datetime,
            shipped_datetime,
            delivered_datetime,
            -- Replace missing values with descriptive default values.
            COALESCE(sale_event, 'Business As Usual') AS sale_event,
            device,
            payment_method,
            coupon_used,
            coupon_discount,
            shipping_fee,
            cod_fee,
            items_count,
            order_value,
            amount_paid,
            order_status,
            COALESCE(cancel_reason, 'No Reason Given') AS cancel_reason,
            -- Retain one record for each order.
            ROW_NUMBER() OVER (
                PARTITION BY order_id
                ORDER BY order_datetime
            ) AS RN
        FROM bronze.returnstable
    ) t
    WHERE RN = 1;


    -- ==========================================
    -- Load Silver Products
    -- ==========================================

    TRUNCATE TABLE silver.products;

    INSERT INTO silver.products (
        product_id,
        category,
        sub_category,
        brand,
        is_size_based,
        product_avg_rating,
        product_rating_count
    )
    SELECT
        product_id,
        category,
        sub_category,
        brand,
        is_size_based,
        product_avg_rating,
        product_rating_count
    FROM (
        SELECT
            product_id,
            category,
            sub_category,
            brand,
            is_size_based,
            product_avg_rating,
            product_rating_count,
            -- Assign a row number to identify duplicate product IDs.
            ROW_NUMBER() OVER (
                PARTITION BY product_id
                ORDER BY product_id
            ) AS RN
        FROM bronze.returnstable
    ) t
    WHERE RN = 1
    ORDER BY product_id;


    -- ==========================================
    -- Load Silver Sellers
    -- ==========================================

    TRUNCATE TABLE silver.sellers;

    INSERT INTO silver.sellers (
        seller_id,
        seller_rating,
        fulfilled_by
    )
    SELECT
        seller_id,
        seller_rating,
        fulfilled_by
    FROM (
        SELECT
            seller_id,
            seller_rating,
            fulfilled_by,
            -- Assign a row number to identify duplicate seller IDs.
            ROW_NUMBER() OVER (
                PARTITION BY seller_id
                ORDER BY seller_id
            ) AS RN
        FROM bronze.returnstable
    ) t
    WHERE RN = 1
    ORDER BY seller_id;


    -- ==========================================
    -- Load Silver Order Items
    -- ==========================================

    TRUNCATE TABLE silver.order_items;

    INSERT INTO silver.order_items (
        order_id,
        order_item_id,
        product_id,
        seller_id,
        quantity,
        mrp,
        discount_pct,
        selling_price,
        item_total,
        courier_partner,
        promised_delivery_days,
        actual_delivery_days,
        is_late_delivery,
        item_status,
        is_returned,
        review_rating
    )
    SELECT
        order_id,
        order_item_id,
        product_id,
        seller_id,
        quantity,
        mrp,
        discount_pct,
        selling_price,
        item_total,
        courier_partner,
        promised_delivery_days,
        -- Convert decimal-formatted values into integers.
        CAST(CAST(actual_delivery_days AS DECIMAL(10,2)) AS INT) AS actual_delivery_days,
        -- Convert numeric delivery flags into readable text values.
        CASE
            WHEN is_late_delivery = 1.0 THEN 'True'
            ELSE 'False'
        END AS is_late_delivery,
        item_status,
        is_returned,
        review_rating
    FROM bronze.returnstable;


    -- ==========================================
    -- Load Silver Returns
    -- ==========================================

    TRUNCATE TABLE silver.returns;

    INSERT INTO silver.returns (
        return_id,
        order_id,
        order_item_id,
        return_requested_date,
        days_to_return,
        return_reason,
        return_status
    )
    SELECT
        return_id,
        order_id,
        order_item_id,
        return_requested_date,
        CAST(CAST(days_to_return AS DECIMAL(10,2)) AS INT) AS days_to_return,
        return_reason,
        return_status
    FROM bronze.returnstable
    WHERE return_id IS NOT NULL
    ORDER BY return_id ASC;


    -- ==========================================
    -- Load Silver Refunds
    -- ==========================================

    TRUNCATE TABLE silver.refunds;

    INSERT INTO silver.refunds (
        return_id,
        refund_mode,
        refund_amount,
        refund_days
    )
    SELECT
        return_id,
        refund_mode,
        refund_amount,
        CAST(CAST(refund_days AS DECIMAL(10,2)) AS INT) AS refund_days
    FROM bronze.returnstable
    WHERE return_id IS NOT NULL
    ORDER BY return_id ASC;

END;
