# AWS S3 to SQL Server ETL Pipeline

A Python ETL project that reads nested order data stored as JSON files in Amazon S3, transforms the data into relational datasets using Pandas, and loads the results into Microsoft SQL Server.

## Overview

This project demonstrates an end-to-end data integration workflow:

1. **Extract** JSON files from an Amazon S3 bucket.
2. **Transform** nested order, customer, and product records into Pandas DataFrames.
3. **Load** customer and product data into SQL Server, use staging tables and SQL update/insert statements, and associate orders with database surrogate keys.

## Architecture

```text
Amazon S3
  |
  | JSON order files
  v
Python ETL (Jupyter Notebook)
  |
  +--> Extract: boto3
  |
  +--> Transform: json + Pandas
  |       |
  |       +--> Orders DataFrame
  |       +--> Products DataFrame
  |       +--> Customers DataFrame
  |
  +--> Load: SQLAlchemy + pyodbc
          |
          +--> SQL Server: customers
          +--> SQL Server: products
          +--> Staging tables
          +--> SQL Server: orders
```

## Technology Stack

- **Python** — ETL orchestration and data processing
- **Pandas** — DataFrame creation, sorting, de-duplication, and joins
- **Boto3** — Amazon S3 access
- **JSON** — Source data format
- **SQLAlchemy** — Database engine and SQL execution
- **pyodbc** — SQL Server connectivity
- **Microsoft SQL Server** — Relational target database
- **Jupyter Notebook** — Development and execution environment

## Source Data

The sample inputs are JSON order records containing:

- Order information: order ID, order date, and total amount
- Customer information: customer ID, name, email, and address
- Product information: product ID, name, category, price, and quantity

The notebook reads `.json` objects from the configured S3 bucket and prefix.

## ETL Process

### 1. Extract

The notebook uses Boto3 to:

- Connect to Amazon S3 using the configured AWS region and credentials.
- List objects under the configured bucket and prefix.
- Select JSON files.
- Read each object and parse its JSON content.

### 2. Transform

The notebook uses Pandas to create three DataFrames:

| DataFrame | Contents |
|---|---|
| `df_orders` | Order details, customer ID, product ID, and quantity |
| `df_products` | Product attributes, with duplicate product IDs reduced to the last sorted record |
| `df_customers` | Customer attributes, with duplicate customer IDs reduced to the last sorted record |

The customer and product records are sorted by their business IDs and order IDs before duplicate records are removed. The order data is expanded to product-level rows.

### 3. Load

The notebook uses SQLAlchemy and pyodbc to connect to SQL Server.

The load function:

- Writes customer and product DataFrames to SQL Server.
- Creates/replaces customer and product staging tables.
- Executes SQL update and insert statements to synchronize customer and product attributes.
- Reads customer and product surrogate keys from SQL Server.
- Joins the order records to those keys.
- Appends the resulting order records to the `orders` table.

The SQL script supplied with the project defines the `customers` and `products` tables.

## Database Design

The notebook expects the following target tables and staging tables:

| Table | Intended role |
|---|---|
| `customers` | Customer dimension |
| `products` | Product dimension |
| `orders` | Order/fact records containing customer and product surrogate keys |
| `customers_stg` | Temporary customer staging data |
| `products_stg` | Temporary product staging data |

The supplied SQL script defines `customers` and `products`, including `customer_sk` and `product_sk` primary keys. It also contains sample `SELECT` statements for inspecting the target and staging tables.

**Important:** The supplied SQL script does not define the `orders` table or specify how the surrogate keys are generated. Confirm these details and create the required schema before running the notebook.

## Setup and Configuration

### Prerequisites

- Python 3.x
- Jupyter Notebook or JupyterLab
- Access to an AWS account and an S3 bucket containing the input JSON files
- Microsoft SQL Server
- A compatible Microsoft SQL Server ODBC driver
- Network access and permissions to connect to S3 and SQL Server

### 1. Clone the repository

```bash
git clone https://github.com/AnalyticswithPrajwal/AWS-S3-to-SQL-Server-ETL-Pipeline.git
cd AWS-S3-to-SQL-Server-ETL-Pipeline
```

### 2. Create and activate a virtual environment

```bash
python -m venv .venv
```

Windows:

```bash
.venv\Scripts\activate
```

macOS/Linux:

```bash
source .venv/bin/activate
```

### 3. Configure AWS and SQL Server

Copy `config/config_example.ini` to a local `config.ini` in the project root (or update the notebook's configuration path to match your chosen location).

Replace the placeholders with your own settings:

```ini
[aws]
region = YOUR_AWS_REGION
access_key = YOUR_AWS_ACCESS_KEY
secret_key = YOUR_AWS_SECRET_KEY
bucket_name = YOUR_S3_BUCKET
prefix =

[database]
server = YOUR_SQL_SERVER
database = YOUR_DATABASE
driver = YOUR_ODBC_DRIVER
trusted_connection = yes
```

The notebook currently reads `config.ini` from its working directory. If you keep the example under `config/`, either copy it to the project root locally or change the notebook to read `config/config.ini`.

**Security:** Never commit `config.ini`, AWS access keys, passwords, connection strings, or real customer data. Prefer an IAM role or another secure AWS credential provider over long-lived access keys where possible.

### 4. Prepare the SQL Server schema

Review and execute `SQL_table _creation_scripts.sql` in the intended SQL Server database. Before running the ETL notebook, verify that:

- The `customers` and `products` surrogate keys are generated or supplied correctly.
- The `orders` table exists and has columns compatible with the notebook output.
- Staging-table permissions are available.
- Data types and key constraints match the source data and joins.

### 5. Run the notebook

```bash
jupyter notebook
```

Open `notebooks/s3_sqlserver_etl.ipynb`, set the configuration path appropriately, and execute the notebook after completing the schema and code checks above.

## Validation and Results

Do not describe the pipeline as successfully executed until you have run it against an accessible S3 bucket and SQL Server database and checked the resulting rows.

Useful validation queries after a successful run:

```sql
SELECT * FROM customers;
SELECT * FROM products;
SELECT * FROM orders;
```

## Future Improvements

- Add automated data-quality checks and unit tests.
- Add robust logging and exception handling.
- Implement S3 pagination.
- Make dimension upserts and order loads safe to rerun.
- Add a requirements lock file or pinned dependency versions.
- Add a small synthetic test dataset and documented expected results.
- Consider orchestration and scheduling once the core pipeline is reliable.
