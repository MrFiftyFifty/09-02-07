-- Database Creation Script for Shoe Sales System
-- This script creates the database and sets up encoding for proper UTF-8 support

-- Drop database if exists (for idempotency)
DROP DATABASE IF EXISTS shoe_sales;

-- Create new database with UTF-8 encoding
CREATE DATABASE shoe_sales
    WITH 
    OWNER = postgres
    ENCODING = 'UTF8'
    LC_COLLATE = 'en_US.UTF-8'
    LC_CTYPE = 'en_US.UTF-8'
    TEMPLATE = template0
    CONNECTION LIMIT = -1;

COMMENT ON DATABASE shoe_sales IS 'Database for shoe sales management system';

-- Connect to the newly created database
\c shoe_sales
