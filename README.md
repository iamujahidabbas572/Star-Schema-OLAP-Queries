# EduLearn Data Warehouse Implementation

This repository contains the implementation of a Data Warehouse for the **EduLearn** sales system. It encompasses the design of a dimensional model (Star Schema), the creation of physical database structures with fact and dimension tables, sample data population, and complex OLAP analytical queries.

## Project Contents

- **`Q2 queries.sql`**: The primary SQL script that handles:
  - Database schema creation (`edulearn_dw`).
  - Dimensional tables setup (`dim_product`, `dim_customer`, `dim_time`, `dim_store`, `dim_payment`).
  - Fact table setup (`fact_sales`).
  - Sample data insertion.
  - Advanced OLAP queries including `ROLLUP`, conditional aggregation (pivoting), and multi-dimensional analysis.
- **`Untitled diagram-2025-10-21-195121.mmd`**: A Mermaid.js entity-relationship diagram illustrating the star schema.
- **`star schema.png` & `tree hierarchy.png`**: Visual diagrams detailing the star schema and dimensional hierarchies.
- **`Report_MujahidAbbas.docx`**: The comprehensive project report outlining design choices, schema definitions, and analytical insights.

## Features

- **Star Schema Architecture**: A robust dimensional model connecting a central sales fact table to five distinct dimensions.
- **Advanced OLAP Queries**: 
  - `ROLLUP` functionality for sub-totals and grand totals.
  - Emulation of `CUBE` grouping via `UNION ALL`.
  - Conditional aggregations to create pivot tables.
  - Period-over-period comparison (e.g., Month-over-Month sales variance).
  - Drill-down analysis from Category to specific Products.

## Usage

To deploy the data warehouse and test the queries:
1. Load `Q2 queries.sql` into a MySQL/MariaDB database environment.
2. Run the script to generate the database, populate the data, and execute the analytical operations.
