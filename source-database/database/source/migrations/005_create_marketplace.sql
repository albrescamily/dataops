CREATE TABLE marketplace.sellers (
    seller_id VARCHAR(32) PRIMARY KEY,
    zip_code_prefix VARCHAR(5),
    city TEXT,
    state CHAR(2)
);
