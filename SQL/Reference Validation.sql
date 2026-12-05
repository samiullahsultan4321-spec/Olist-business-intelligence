SELECT COUNT(*) AS OrphanOrderItems
FROM stg.order_items oi
LEFT JOIN stg.orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- no order_item exists without order_id

SELECT COUNT(*) AS OrphanOrderItems
FROM stg.order_items oi
LEFT JOIN stg.products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

-- every order_item's product is valid 

SELECT COUNT(*) AS OrphanOrderItems
FROM stg.order_items oi
LEFT JOIN stg.sellers s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;

-- every seller id is valid

SELECT COUNT(*) AS OrphanOrderItems
FROM stg.orders o
LEFT JOIN stg.customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- every customer record is also valid

SELECT COUNT(*) AS OrphanOrderItems
FROM stg.order_payments op
LEFT JOIN stg.orders o
    ON op.order_id = o.order_id
WHERE o.order_id IS NULL;

-- every order payments is valid

SELECT COUNT(*) AS OrphanOrderItems
FROM stg.order_reviews orw
LEFT JOIN stg.orders o
    ON orw.order_id = o.order_id
WHERE o.order_id IS NULL;

-- every review is valid

SELECT COUNT(*) AS OrphanOrderItems
FROM stg.category c
LEFT JOIN stg.products p
    ON c.category_name = p.product_category_name
WHERE p.product_category_name IS NULL;

-- only 1 is null