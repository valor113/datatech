-- Active: 1790427590514@@127.0.0.1@5432@northwind_elt

\set ON_ERROR_STOP on
\encoding UTF8

CREATE SCHEMA IF NOT EXISTS gold;

BEGIN;


DROP TABLE IF EXISTS gold.fact_sales;
DROP TABLE IF EXISTS gold.dim_product;
DROP TABLE IF EXISTS gold.dim_category;
DROP TABLE IF EXISTS gold.dim_supplier;
DROP TABLE IF EXISTS gold.dim_customer;
DROP TABLE IF EXISTS gold.dim_employee;
DROP TABLE IF EXISTS gold.dim_date;



CREATE TABLE gold.dim_category (
    category_id INT PRIMARY KEY,
    category_name TEXT,
    description TEXT
);

CREATE TABLE gold.dim_supplier (
    supplier_id INT PRIMARY KEY,
    supplier_name TEXT,
    contact_name TEXT,
    address TEXT,
    city TEXT,
    postal_code TEXT,
    country TEXT,
    phone TEXT
);

CREATE TABLE gold.dim_product (
    product_id INT PRIMARY KEY,
    product_name TEXT,
    unit TEXT,
    price DECIMAL(10,2),
    category_id INT REFERENCES gold.dim_category(category_id),
    supplier_id INT REFERENCES gold.dim_supplier(supplier_id)
);

CREATE TABLE gold.dim_customer (
    customer_id INT PRIMARY KEY,
    customer_name TEXT,
    contact_name TEXT,
    address TEXT,
    city TEXT,
    postal_code TEXT,
    country TEXT
);

CREATE TABLE gold.dim_employee (
    employee_id INT PRIMARY KEY,
    first_name TEXT,
    last_name TEXT,
    birth_date DATE
);

CREATE TABLE gold.dim_date (
    date_id INT PRIMARY KEY,
    order_date DATE,
    day INT,
    month INT,
    year INT,
    day_of_week INT,
    day_name TEXT,
    week INT,
    month_name TEXT,
    quarter INT
);


CREATE TABLE gold.fact_sales (
    order_detail_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT REFERENCES gold.dim_product(product_id),
    customer_id INT REFERENCES gold.dim_customer(customer_id),
    employee_id INT REFERENCES gold.dim_employee(employee_id),
    date_id INT REFERENCES gold.dim_date(date_id),
    quantity INT,
    unit_price DECIMAL(10,2),
    total_amount DECIMAL(12,2)
);



CREATE INDEX ON gold.fact_sales(product_id);
CREATE INDEX ON gold.fact_sales(customer_id);
CREATE INDEX ON gold.fact_sales(employee_id);
CREATE INDEX ON gold.fact_sales(date_id);

CREATE INDEX ON gold.dim_product(category_id);
CREATE INDEX ON gold.dim_product(supplier_id);


INSERT INTO gold.dim_category
SELECT
    category_id,
    category_name,
    description
FROM silver.stg_categories;


INSERT INTO gold.dim_supplier
SELECT
    supplier_id,
    supplier_name,
    contact_name,
    address,
    city,
    postal_code,
    country,
    phone
FROM silver.stg_suppliers;


INSERT INTO gold.dim_product
SELECT
    product_id,
    product_name,
    unit,
    price,
    category_id,
    supplier_id
FROM silver.stg_products;


INSERT INTO gold.dim_customer
SELECT
    customer_id,
    customer_name,
    contact_name,
    address,
    city,
    postal_code,
    country
FROM silver.stg_customers;


INSERT INTO gold.dim_employee
SELECT
    employee_id,
    first_name,
    last_name,
    birth_date::DATE
FROM silver.stg_employees;


INSERT INTO gold.dim_date
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INT,
    d::DATE,
    EXTRACT(DAY FROM d)::INT,
    EXTRACT(MONTH FROM d)::INT,
    EXTRACT(YEAR FROM d)::INT,
    EXTRACT(ISODOW FROM d)::INT,
    TRIM(TO_CHAR(d, 'Day')),
    EXTRACT(WEEK FROM d)::INT,
    TRIM(TO_CHAR(d, 'Month')),
    EXTRACT(QUARTER FROM d)::INT
FROM GENERATE_SERIES(
    (SELECT MIN(order_date)::DATE FROM silver.stg_orders),
    (SELECT MAX(order_date)::DATE FROM silver.stg_orders),
    INTERVAL '1 day'
) AS gs(d);


INSERT INTO gold.fact_sales (
    order_detail_id,
    order_id,
    product_id,
    customer_id,
    employee_id,
    date_id,
    quantity,
    unit_price,
    total_amount
)
SELECT
    od.order_detail_id,
    od.order_id,
    od.product_id,
    o.customer_id,
    o.employee_id,
    TO_CHAR(o.order_date, 'YYYYMMDD')::INT,
    od.quantity,
    p.price,
    od.quantity * p.price
FROM silver.stg_orderdetails od
JOIN silver.stg_orders o
    ON od.order_id = o.order_id
JOIN silver.stg_products p
    ON od.product_id = p.product_id;

COMMIT;

SELECT * FROM gold.dim_category LIMIT 10;
SELECT * FROM gold.dim_supplier LIMIT 10;
SELECT * FROM gold.dim_product LIMIT 10;
SELECT * FROM gold.dim_customer LIMIT 10;
SELECT * FROM gold.dim_employee LIMIT 10;
SELECT * FROM gold.dim_date LIMIT 10;
SELECT * FROM gold.fact_sales LIMIT 10;