
CREATE TABLE dw.DimCustomer
(
    CustomerKey INT IDENTITY(1,1) PRIMARY KEY,
    customer_id VARCHAR(50) NOT NULL UNIQUE,
    customer_unique_id VARCHAR(50) NOT NULL,
    customer_zip_code_prefix VARCHAR(10),
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);
INSERT INTO dw.DimCustomer
(
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
)
SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM stg.customers;

Select Count(*) from dw.DimCustomer;
Select top 10 * from dw.DimCustomer;

-- one dimension table dw.DimCustomer is created and data is loaded into it.
select count(*) from stg.products where product_category_name is NULL;
drop table dw.DimProduct;
CREATE TABLE dw.DimProduct
(
    ProductKey INT IDENTITY(1,1) PRIMARY KEY,
    product_id VARCHAR(50) NOT NULL UNIQUE,
    product_category VARCHAR(50),
    product_name_length INT,
    product_description_length INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_width_cm INT,
    product_height_cm INT
);
INSERT INTO dw.DimProduct
(
    product_id,
    product_category,
    product_name_length,
    product_description_length,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_width_cm,
    product_height_cm

)
SELECT
    product_id,
    product_category_name,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_width_cm,
    product_height_cm
FROM stg.products;

Select Count(*) from dw.DimProduct;
Select Count(*) from stg.Products;
Select top 10 * from dw.DimProduct;

-- Products data is added as a dimension
drop table dw.DimSeller;
CREATE TABLE dw.DimSeller
(
    SellerKey INT IDENTITY(1,1) PRIMARY KEY,
    seller_id VARCHAR(50) NOT NULL UNIQUE,
    seller_zip_code_prefix VARCHAR(50),
    seller_city VARCHAR(50),
    seller_state VARCHAR(10)
);
INSERT INTO dw.DimSeller
(
    seller_id, 
    seller_zip_code_prefix, 
    seller_city,
    seller_state
)
SELECT
    seller_id, 
    seller_zip_code_prefix, 
    seller_city,
    seller_state
FROM stg.sellers;

Select Count(*) from dw.DimSeller;
Select Count(*) from stg.Sellers;
Select top 10 * from dw.DimSeller;

-- Seller dimension is added.

CREATE TABLE dw.DimDate
(
    DateKey INT PRIMARY KEY,
    FullDate DATE NOT NULL UNIQUE,
    DayNumber INT,
    DayName VARCHAR(20),
    MonthNumber INT,
    MonthName VARCHAR(20),
    QuarterNumber INT,
    YearNumber INT,
    IsWeekend BIT
);

SELECT
    MIN(order_purchase_timestamp) AS FirstPurchase,
    MAX(order_purchase_timestamp) AS LastPurchase,
    MIN(order_approved_at) AS FirstApproval,
    MAX(order_approved_at) AS LastApproval,
    MIN(order_delivered_customer_date) AS FirstDelivery,
    MAX(order_delivered_customer_date) AS LastDelivery,
    MIN(order_estimated_delivery_date) AS FirstEstimatedDelivery,
    MAX(order_estimated_delivery_date) AS LastEstimatedDelivery
FROM stg.orders;

WITH Calendar AS
(
    SELECT CAST('2016-01-01' AS DATE) AS FullDate

    UNION ALL

    SELECT DATEADD(DAY, 1, FullDate)
    FROM Calendar
    WHERE FullDate < '2018-12-31'
)
INSERT INTO dw.DimDate
(
    DateKey,
    FullDate,
    DayNumber,
    DayName,
    MonthNumber,
    MonthName,
    QuarterNumber,
    YearNumber,
    IsWeekend
)
SELECT
    CONVERT(INT, FORMAT(FullDate, 'yyyyMMdd')),
    FullDate,
    DAY(FullDate),
    DATENAME(WEEKDAY, FullDate),
    MONTH(FullDate),
    DATENAME(MONTH, FullDate),
    DATEPART(QUARTER, FullDate),
    YEAR(FullDate),
    CASE
        WHEN DATENAME(WEEKDAY, FullDate) IN ('Saturday', 'Sunday')
        THEN 1
        ELSE 0
    END
FROM Calendar
OPTION (MAXRECURSION 0);

SELECT
    MIN(FullDate) AS FirstDate,
    MAX(FullDate) AS LastDate,
    COUNT(*) AS TotalDates
FROM dw.DimDate;

-- Date dimension table is created which contain dates from 2016 to 2018.
drop table dw.DimPaymentType
CREATE TABLE dw.DimPaymentType
(
    payment_type_key INT IDENTITY(1,1) PRIMARY KEY,
    payment_type VARCHAR(20) NOT NULL UNIQUE
)
INSERT INTO dw.DimPaymentType
(
    payment_type)
SELECT DISTINCT payment_type from stg.order_payments;

select * from dw.DimPaymentType;

-- dimension table of payment type is added
-- ...........now fact tables..........

CREATE TABLE dw.FactOrders
(
    OrderKey INT IDENTITY(1,1) PRIMARY KEY,

    order_id VARCHAR(50) NOT NULL UNIQUE,

    CustomerKey INT NOT NULL,

    PurchaseDateKey INT NOT NULL,
    ApprovalDateKey INT,
    CarrierDateKey INT,
    DeliveryDateKey INT,
    EstimatedDeliveryDateKey INT,

    order_status VARCHAR(30),

    DeliveryDays INT,
    EstimatedDeliveryDays INT,
    DeliveryDelayDays INT,

    FOREIGN KEY (CustomerKey)
        REFERENCES dw.DimCustomer(CustomerKey),

    FOREIGN KEY (PurchaseDateKey)
        REFERENCES dw.DimDate(DateKey),

    FOREIGN KEY (ApprovalDateKey)
        REFERENCES dw.DimDate(DateKey),

    FOREIGN KEY (CarrierDateKey)
        REFERENCES dw.DimDate(DateKey),

    FOREIGN KEY (DeliveryDateKey)
        REFERENCES dw.DimDate(DateKey),

    FOREIGN KEY (EstimatedDeliveryDateKey)
        REFERENCES dw.DimDate(DateKey)
);

INSERT INTO dw.FactOrders
(
    order_id,
    CustomerKey,
    PurchaseDateKey,
    ApprovalDateKey,
    CarrierDateKey,
    DeliveryDateKey,
    EstimatedDeliveryDateKey,
    order_status,
    DeliveryDays,
    EstimatedDeliveryDays,
    DeliveryDelayDays
)
SELECT
    o.order_id,
    c.CustomerKey,

    CONVERT(INT, FORMAT(o.order_purchase_timestamp, 'yyyyMMdd')),
    CONVERT(INT, FORMAT(o.order_approved_at, 'yyyyMMdd')),
    CONVERT(INT, FORMAT(o.order_delivered_carrier_date, 'yyyyMMdd')),
    CONVERT(INT, FORMAT(o.order_delivered_customer_date, 'yyyyMMdd')),
    CONVERT(INT, FORMAT(o.order_estimated_delivery_date, 'yyyyMMdd')),

    o.order_status,

    DATEDIFF(DAY, o.order_purchase_timestamp,
                  o.order_delivered_customer_date),

    DATEDIFF(DAY, o.order_purchase_timestamp,
                  o.order_estimated_delivery_date),

    DATEDIFF(DAY, o.order_estimated_delivery_date,
                  o.order_delivered_customer_date)

FROM stg.orders o
INNER JOIN dw.DimCustomer c
    ON o.customer_id = c.customer_id;

SELECT TOP 10 *
FROM dw.FactOrders;

-- Fact table of orders is added.
drop table dw.FactOrderItems;
CREATE TABLE dw.FactOrderItems
(
    OrderItemKey INT IDENTITY(1,1) PRIMARY KEY,

    OrderKey INT NOT NULL,
    order_id VARCHAR(50) NOT NULL,
    order_item_id INT NOT NULL,

    ProductKey INT NOT NULL,
    SellerKey INT NOT NULL,

    shipping_limit_date DATETIME2,
    price DECIMAL(18,2),
    freight_value DECIMAL(18,2),

    CONSTRAINT UQ_FactOrderItems
        UNIQUE (order_id, order_item_id),

    FOREIGN KEY (OrderKey)
        REFERENCES dw.FactOrders(OrderKey),

    FOREIGN KEY (ProductKey)
        REFERENCES dw.DimProduct(ProductKey),

    FOREIGN KEY (SellerKey)
        REFERENCES dw.DimSeller(SellerKey),
);
INSERT INTO dw.FactOrderItems
(
    OrderKey,
    order_id,
    order_item_id,
    ProductKey,
    SellerKey,
    shipping_limit_date,
    price,
    freight_value
)
SELECT
    fo.OrderKey,
    oi.order_id,
    oi.order_item_id,
    p.ProductKey,
    s.SellerKey,
    oi.shipping_limit_date,
    oi.price,
    oi.freight_value

FROM stg.order_items AS oi

INNER JOIN dw.FactOrders AS fo
    ON oi.order_id = fo.order_id

INNER JOIN stg.orders AS o
    ON oi.order_id = o.order_id

INNER JOIN dw.DimProduct AS p
    ON oi.product_id = p.product_id

INNER JOIN dw.DimSeller AS s
    ON oi.seller_id = s.seller_id;
SELECT COUNT(*) AS WarehouseRows
FROM dw.FactOrderItems;

SELECT COUNT(*) AS StagingRows
FROM stg.order_items;

SELECT TOP 10 *
FROM dw.FactOrderItems;

-- fact order item is added
drop table dw.FactPayments
CREATE TABLE dw.FactPayments
(
    PaymentKey INT IDENTITY(1,1) PRIMARY KEY,

    OrderKey INT NOT NULL,

    order_id VARCHAR(50) NOT NULL,
    payment_sequential INT NOT NULL,

    PaymentTypeKey INT NOT NULL,

    payment_installments INT,
    payment_value DECIMAL(18,2),

    CONSTRAINT UQ_FactPayments
        UNIQUE (order_id, payment_sequential),

    FOREIGN KEY (OrderKey)
        REFERENCES dw.FactOrders(OrderKey),

    FOREIGN KEY (PaymentTypeKey)
        REFERENCES dw.DimPaymentType(payment_type_key)
);

INSERT INTO dw.FactPayments
(
    OrderKey,
    order_id,
    payment_sequential,
    PaymentTypeKey,
    payment_installments,
    payment_value
)
SELECT
    fo.OrderKey,
    op.order_id,
    op.payment_sequential,
    pt.payment_type_key,
    op.payment_installments,
    op.payment_value

FROM stg.order_payments op

INNER JOIN dw.FactOrders fo
    ON op.order_id = fo.order_id

INNER JOIN dw.DimPaymentType pt
    ON op.payment_type = pt.payment_type;

select count(*) from dw.FactPayments;
select count(*) from stg.order_payments;
select top 10 * from dw.FactPayments;

-- fact table of order payment is added...


-- FactOrders: one row per order
SELECT order_id, COUNT(*) AS DuplicateCount
FROM dw.FactOrders
GROUP BY order_id
HAVING COUNT(*) > 1;


-- FactOrderItems: one row per order item
SELECT order_id, order_item_id, COUNT(*) AS DuplicateCount
FROM dw.FactOrderItems
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;


-- FactPayments: one row per payment sequence per order
SELECT order_id, payment_sequential, COUNT(*) AS DuplicateCount
FROM dw.FactPayments
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1;

-- FactOrders
SELECT COUNT(*) AS InvalidCustomers
FROM dw.FactOrders f
LEFT JOIN dw.DimCustomer d
    ON f.CustomerKey = d.CustomerKey
WHERE d.CustomerKey IS NULL;


-- FactOrderItems
SELECT COUNT(*) AS InvalidOrders
FROM dw.FactOrderItems f
LEFT JOIN dw.FactOrders d
    ON f.OrderKey = d.OrderKey
WHERE d.OrderKey IS NULL;


SELECT COUNT(*) AS InvalidProducts
FROM dw.FactOrderItems f
LEFT JOIN dw.DimProduct d
    ON f.ProductKey = d.ProductKey
WHERE d.ProductKey IS NULL;


SELECT COUNT(*) AS InvalidSellers
FROM dw.FactOrderItems f
LEFT JOIN dw.DimSeller d
    ON f.SellerKey = d.SellerKey
WHERE d.SellerKey IS NULL;


-- FactPayments
SELECT COUNT(*) AS InvalidPaymentOrders
FROM dw.FactPayments f
LEFT JOIN dw.FactOrders d
    ON f.OrderKey = d.OrderKey
WHERE d.OrderKey IS NULL;


SELECT COUNT(*) AS InvalidPaymentTypes
FROM dw.FactPayments f
LEFT JOIN dw.DimPaymentType d
    ON f.PaymentTypeKey = d.payment_type_key
WHERE d.payment_type_key IS NULL;

SELECT
    SUM(price) AS TotalSales,
    SUM(freight_value) AS TotalFreight,
    COUNT(*) AS TotalItems
FROM dw.FactOrderItems;

SELECT
    SUM(price) AS TotalSales,
    SUM(freight_value) AS TotalFreight,
    COUNT(*) AS TotalItems
FROM stg.order_items;

SELECT
    SUM(payment_value) AS TotalPayments,
    COUNT(*) AS TotalPaymentRecords
FROM dw.FactPayments;

SELECT
    SUM(payment_value) AS TotalPayments,
    COUNT(*) AS TotalPaymentRecords
FROM stg.order_payments;

SELECT
    COUNT(*) AS TotalOrders,
    SUM(CASE WHEN DeliveryDays IS NOT NULL THEN 1 ELSE 0 END)
        AS DeliveredOrders,
    AVG(CAST(DeliveryDays AS DECIMAL(10,2)))
        AS AverageDeliveryDays
FROM dw.FactOrders;
