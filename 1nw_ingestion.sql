-- Active: 1790427590514@@127.0.0.1@5432@northwind_elt

\set ON_ERROR_STOP on
\encoding UTF8

CREATE SCHEMA IF NOT EXISTS bronze;

CREATE TABLE IF NOT EXISTS bronze.categories (
    categoryid INT,
    categoryname TEXT,
    description TEXT,
    _source_file TEXT DEFAULT 'categories.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.customers (
    customerid INT,
    customername TEXT,
    contactname TEXT,
    address TEXT,
    city TEXT,
    postalcode TEXT,
    country TEXT,
    _source_file TEXT DEFAULT 'customers.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.employees (
    employeeid INT,
    lastname TEXT,
    firstname TEXT,
    birthdate TIMESTAMP,
    photo TEXT,
    notes TEXT,
    _source_file TEXT DEFAULT 'employees.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.orderdetails (
    orderdetailid INT,
    orderid INT,
    productid INT,
    quantity INT,
    _source_file TEXT DEFAULT 'orderdetails.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.orders (
    orderid INT,
    customerid INT,
    employeeid INT,
    orderdate TIMESTAMP,
    shipperid INT,
    _source_file TEXT DEFAULT 'orders.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.products (
    productid INT,
    productname TEXT,
    supplierid INT,
    categoryid INT,
    unit TEXT,
    price NUMERIC(10,2),
    _source_file TEXT DEFAULT 'products.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.shippers (
    shipperid INT,
    shippername TEXT,
    phone TEXT,
    _source_file TEXT DEFAULT 'shippers.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.suppliers (
    supplierid INT,
    suppliername TEXT,
    contactname TEXT,
    address TEXT,
    city TEXT,
    postalcode TEXT,
    country TEXT,
    phone TEXT,
    _source_file TEXT DEFAULT 'suppliers.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

BEGIN;

TRUNCATE bronze.categories;
TRUNCATE bronze.customers;
TRUNCATE bronze.employees;
TRUNCATE bronze.orderdetails;
TRUNCATE bronze.orders;
TRUNCATE bronze.products;
TRUNCATE bronze.shippers;
TRUNCATE bronze.suppliers;

\COPY bronze.categories (categoryid, categoryname, description) FROM 'Imports/week9_data/Northwind/categories.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';')
\COPY bronze.customers (customerid, customername, contactname, address, city, postalcode, country) FROM 'Imports/week9_data/Northwind/customers.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';')
\COPY bronze.employees (employeeid, lastname, firstname, birthdate, photo, notes) FROM 'Imports/week9_data/Northwind/employees.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';')
\COPY bronze.orderdetails (orderdetailid, orderid, productid, quantity) FROM 'Imports/week9_data/Northwind/orderdetails.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';')
\COPY bronze.orders (orderid, customerid, employeeid, orderdate, shipperid) FROM 'Imports/week9_data/Northwind/orders.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';')
\COPY bronze.products (productid, productname, supplierid, categoryid, unit, price) FROM 'Imports/week9_data/Northwind/products.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';')
\COPY bronze.shippers (shipperid, shippername, phone) FROM 'Imports/week9_data/Northwind/shippers.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';')
\COPY bronze.suppliers (supplierid, suppliername, contactname, address, city, postalcode, country, phone) FROM 'Imports/week9_data/Northwind/suppliers.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';')

COMMIT;

SELECT * FROM bronze.customers LIMIT 10;
SELECT * FROM bronze.orders LIMIT 10;
SELECT * FROM bronze.products LIMIT 10;