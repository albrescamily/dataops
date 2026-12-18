CREATE TABLE sales.orders (
    order_id VARCHAR(32) PRIMARY KEY,
    customer_id VARCHAR(32) NOT NULL REFERENCES crm.customers(customer_id),
    order_status TEXT NOT NULL,
    purchase_timestamp TIMESTAMP,
    approved_at TIMESTAMP,
    delivered_carrier_date TIMESTAMP,
    delivered_customer_date TIMESTAMP,
    estimated_delivery_date TIMESTAMP
);
CREATE TABLE sales.order_items (
    order_id VARCHAR(32) NOT NULL REFERENCES sales.orders(order_id),
    order_item_id INTEGER NOT NULL,
    product_id VARCHAR(32) NOT NULL REFERENCES catalog.products(product_id),
    seller_id VARCHAR(32) NOT NULL REFERENCES marketplace.sellers(seller_id),
    shipping_limit_date TIMESTAMP,
    price NUMERIC(12,2) NOT NULL,
    freight_value NUMERIC(12,2) NOT NULL,
    PRIMARY KEY (order_id, order_item_id)
);
CREATE TABLE sales.order_reviews (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    review_id VARCHAR(32) NOT NULL,
    order_id VARCHAR(32) NOT NULL REFERENCES sales.orders(order_id),
    review_score SMALLINT NOT NULL CHECK (review_score BETWEEN 1 AND 5),
    comment_title TEXT,
    comment_message TEXT,
    creation_date TIMESTAMP,
    answer_timestamp TIMESTAMP
);
CREATE INDEX idx_orders_customer ON sales.orders(customer_id);
CREATE INDEX idx_orders_purchase ON sales.orders(purchase_timestamp);
CREATE INDEX idx_items_product ON sales.order_items(product_id);
CREATE INDEX idx_items_seller ON sales.order_items(seller_id);
CREATE INDEX idx_reviews_order ON sales.order_reviews(order_id);
