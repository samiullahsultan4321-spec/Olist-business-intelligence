SELECT
    order_status,
    COUNT(*) AS TotalOrders,
    SUM(CASE WHEN order_approved_at IS NULL THEN 1 ELSE 0 END) AS MissingApproval,
    SUM(CASE WHEN order_delivered_carrier_date IS NULL THEN 1 ELSE 0 END) AS MissingCarrier,
    SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END) AS MissingDelivery
FROM stg.orders
GROUP BY order_status
ORDER BY TotalOrders DESC;

-- every order status is relevant and null values are understandable.

SELECT
    COUNT(*) AS TotalRecords,
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS MissingOrderID,
    SUM(CASE WHEN order_item_id IS NULL THEN 1 ELSE 0 END) AS MissingItemID,
    SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END) AS MissingProductID,
    SUM(CASE WHEN seller_id IS NULL THEN 1 ELSE 0 END) AS MissingSellerID,
    SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END) AS MissingPrice,
    SUM(CASE WHEN freight_value IS NULL THEN 1 ELSE 0 END) AS MissingFreight
FROM stg.order_items;

-- order_items has no NULL values.

SELECT
    COUNT(*) AS TotalRecords,
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS MissingOrderID,
    SUM(CASE WHEN payment_sequential IS NULL THEN 1 ELSE 0 END) AS MissingPaymentSequence,
    SUM(CASE WHEN payment_type IS NULL THEN 1 ELSE 0 END) AS MissingPaymentType,
    SUM(CASE WHEN payment_installments IS NULL THEN 1 ELSE 0 END) AS MissingInstallments,
    SUM(CASE WHEN payment_value IS NULL THEN 1 ELSE 0 END) AS MissingPaymentValue
FROM stg.order_payments;

-- order payments have no nulls.

SELECT
    COUNT(*) AS TotalRecords,
    SUM(CASE WHEN review_id IS NULL THEN 1 ELSE 0 END) AS MissingReviewID,
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS MissingOrderID,
    SUM(CASE WHEN review_score IS NULL THEN 1 ELSE 0 END) AS MissingReviewScore,
    SUM(CASE WHEN review_comment_title IS NULL THEN 1 ELSE 0 END) AS MissingCommentTitle,
    SUM(CASE WHEN review_comment_message IS NULL THEN 1 ELSE 0 END) AS MissingComment,
    SUM(CASE WHEN review_creation_date IS NULL THEN 1 ELSE 0 END) AS MissingCreationDate,
    SUM(CASE WHEN review_answer_timestamp IS NULL THEN 1 ELSE 0 END) AS MissingAnswerDate
FROM stg.order_reviews;

-- Only some comments are nulls which is not a data quality problem.

SELECT
    COUNT(*) AS TotalRecords,
    SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END) AS MissingProductID,
    SUM(CASE WHEN product_category_name IS NULL THEN 1 ELSE 0 END) AS MissingCategory,
    SUM(CASE WHEN product_name_lenght IS NULL THEN 1 ELSE 0 END) AS MissingNameLength,
    SUM(CASE WHEN product_description_lenght IS NULL THEN 1 ELSE 0 END) AS MissingDescriptionLength,
    SUM(CASE WHEN product_photos_qty IS NULL THEN 1 ELSE 0 END) AS MissingPhotos,
    SUM(CASE WHEN product_weight_g IS NULL THEN 1 ELSE 0 END) AS MissingWeight,
    SUM(CASE WHEN product_length_cm IS NULL THEN 1 ELSE 0 END) AS MissingLength,
    SUM(CASE WHEN product_height_cm IS NULL THEN 1 ELSE 0 END) AS MissingHeight,
    SUM(CASE WHEN product_width_cm IS NULL THEN 1 ELSE 0 END) AS MissingWidth
FROM stg.products;

-- no null identifiers which is good but others can be handled later if needed.

SELECT
    COUNT(*) AS TotalRecords,
    SUM(CASE WHEN seller_id IS NULL THEN 1 ELSE 0 END) AS MissingSellerID,
    SUM(CASE WHEN seller_zip_code_prefix IS NULL THEN 1 ELSE 0 END) AS MissingZipCode,
    SUM(CASE WHEN seller_city IS NULL THEN 1 ELSE 0 END) AS MissingCity,
    SUM(CASE WHEN seller_state IS NULL THEN 1 ELSE 0 END) AS MissingState
FROM stg.sellers;

-- no null found

SELECT
    COUNT(*) AS TotalRecords,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS MissingCustomerID,
    SUM(CASE WHEN customer_unique_id IS NULL THEN 1 ELSE 0 END) AS MissingUniqueID,
    SUM(CASE WHEN customer_zip_code_prefix IS NULL THEN 1 ELSE 0 END) AS MissingZipCode,
    SUM(CASE WHEN customer_city IS NULL THEN 1 ELSE 0 END) AS MissingCity,
    SUM(CASE WHEN customer_state IS NULL THEN 1 ELSE 0 END) AS MissingState
FROM stg.customers;

-- no null found

SELECT
    COUNT(*) AS TotalRecords,
    SUM(CASE WHEN geolocation_zip_code_prefix IS NULL THEN 1 ELSE 0 END) AS MissingZipCode,
    SUM(CASE WHEN geolocation_lat IS NULL THEN 1 ELSE 0 END) AS MissingLatitude,
    SUM(CASE WHEN geolocation_lng IS NULL THEN 1 ELSE 0 END) AS MissingLongitude,
    SUM(CASE WHEN geolocation_city IS NULL THEN 1 ELSE 0 END) AS MissingCity,
    SUM(CASE WHEN geolocation_state IS NULL THEN 1 ELSE 0 END) AS MissingState
FROM stg.geolocation;

-- no null

SELECT
    COUNT(*) AS TotalRecords,
    SUM(CASE WHEN category_name IS NULL THEN 1 ELSE 0 END) AS MissingCategoryName,
    SUM(CASE WHEN category_name_english IS NULL THEN 1 ELSE 0 END) AS MissingEnglishName
FROM stg.category;

-- no null

