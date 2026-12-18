CREATE TABLE billing.order_payments (
    order_id VARCHAR(32) NOT NULL REFERENCES sales.orders(order_id),
    payment_sequential INTEGER NOT NULL,
    payment_type TEXT NOT NULL,
    payment_installments INTEGER,
    payment_value NUMERIC(12,2) NOT NULL,
    PRIMARY KEY (order_id, payment_sequential)
);
