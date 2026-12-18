CREATE TABLE crm.customers (
    customer_id VARCHAR(32) PRIMARY KEY,
    customer_unique_id VARCHAR(32) NOT NULL,
    zip_code_prefix VARCHAR(5),
    city TEXT,
    state CHAR(2)
);
CREATE INDEX idx_customers_unique_id ON crm.customers(customer_unique_id);
