CREATE TABLE customers (
    customer_sk INT NOT NULL PRIMARY KEY,
    customer_id INT,
    name VARCHAR (50),
    email VARCHAR (50),
    address VARCHAR (MAX)
);

CREATE TABLE products (
    product_sk INT NOT NULL PRIMARY KEY,
    product_id INT,
    name VARCHAR (50),
    category VARCHAR (50),
    price FLOAT
);

SELECT *
FROM   orders;

SELECT *
FROM   customers;

SELECT *
FROM   products;

SELECT *
FROM   customers_stg;

SELECT *
FROM   products_stg;