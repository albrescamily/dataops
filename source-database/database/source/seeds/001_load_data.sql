-- Run on an empty database. COPY reads paths inside the PostgreSQL container.
BEGIN;

COPY reference.geolocation (zip_code_prefix, latitude, longitude, city, state)
FROM '/data/olist_geolocation_dataset.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

COPY crm.customers (customer_id, customer_unique_id, zip_code_prefix, city, state)
FROM '/data/olist_customers_dataset.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

COPY catalog.category_translations (category_name, category_name_english)
FROM '/data/product_category_name_translation.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

COPY catalog.products (product_id, category_name, name_length, description_length, photos_qty, weight_g, length_cm, height_cm, width_cm)
FROM '/data/olist_products_dataset.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

COPY marketplace.sellers (seller_id, zip_code_prefix, city, state)
FROM '/data/olist_sellers_dataset.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

COPY sales.orders (order_id, customer_id, order_status, purchase_timestamp, approved_at, delivered_carrier_date, delivered_customer_date, estimated_delivery_date)
FROM '/data/olist_orders_dataset.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

COPY sales.order_items (order_id, order_item_id, product_id, seller_id, shipping_limit_date, price, freight_value)
FROM '/data/olist_order_items_dataset.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

COPY sales.order_reviews (review_id, order_id, review_score, comment_title, comment_message, creation_date, answer_timestamp)
FROM '/data/olist_order_reviews_dataset.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

COPY billing.order_payments (order_id, payment_sequential, payment_type, payment_installments, payment_value)
FROM '/data/olist_order_payments_dataset.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

COMMIT;
