SELECT order_id, COUNT(*) AS DuplicateCount
FROM stg.orders
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT product_id, COUNT(*) AS DuplicateCount
FROM stg.products
GROUP BY product_id
HAVING COUNT(*) > 1;

SELECT seller_id, COUNT(*) AS DuplicateCount
FROM stg.sellers
GROUP BY seller_id
HAVING COUNT(*) > 1;

SELECT customer_id, COUNT(*) AS DuplicateCount
FROM stg.customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT order_id, order_item_id,
       COUNT(*) AS DuplicateCount
FROM stg.order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

SELECT order_id, payment_sequential,
       COUNT(*) AS DuplicateCount
FROM stg.order_payments
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1;

SELECT review_id, order_id, COUNT(*) AS DuplicateCount
FROM stg.order_reviews
GROUP BY review_id,order_id
HAVING COUNT(*) > 1;