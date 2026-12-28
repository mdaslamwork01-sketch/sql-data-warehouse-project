

/*
========================================================
Create Database and Prepare Data Warehouse
========================================================

Script Purpose:
This script creates a database named 'datawarehouse'
if it does not already exist.

The project will follow a layered architecture:
1. Bronze Layer - Raw Data
2. Silver Layer - Cleaned and Transformed Data
3. Gold Layer - Business-Ready Data

NOTE:
MySQL treats DATABASE and SCHEMA as synonyms.
Therefore, the three layers will be organised
using table naming conventions instead of schemas.

========================================================
*/


-- Create the DataWarehouse database

CREATE DATABASE IF NOT EXISTS datawarehouse;


-- Select the DataWarehouse database

USE datawarehouse;


-- Verify the currently selected database

SELECT DATABASE();


-- Display existing tables

SHOW TABLES;
