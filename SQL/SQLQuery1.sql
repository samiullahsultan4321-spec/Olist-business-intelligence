USE Olist_BI;
GO

SELECT COUNT(*) FROM stg.orders;
SELECT COUNT(*) FROM stg.products;
SELECT COUNT(*) FROM stg.sellers;
SELECT COUNT(*) FROM stg.customers;
SELECT COUNT(*) FROM stg.order_items;
SELECT COUNT(*) FROM stg.order_payments;
SELECT COUNT(*) FROM stg.order_reviews;
SELECT COUNT(*) FROM stg.geolocation;
SELECT COUNT(*) FROM stg.category;