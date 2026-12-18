-- Documentation for schemas, tables and columns, stored in the database catalog.
-- Read it with \dn+, \dt+ and \d+ in psql, or in the object properties in pgAdmin.

COMMENT ON SCHEMA reference IS 'Reference data shared across domains.';
COMMENT ON SCHEMA crm IS 'Customers who placed orders.';
COMMENT ON SCHEMA catalog IS 'Products and product categories.';
COMMENT ON SCHEMA marketplace IS 'Sellers that fulfill orders on the marketplace.';
COMMENT ON SCHEMA sales IS 'Orders, order items and customer reviews.';
COMMENT ON SCHEMA billing IS 'Order payments.';

COMMENT ON TABLE reference.geolocation IS 'Brazilian zip code prefixes with coordinates. Source: olist_geolocation_dataset.csv.';
COMMENT ON COLUMN reference.geolocation.id IS 'Surrogate key generated on load; the source file has no key.';
COMMENT ON COLUMN reference.geolocation.zip_code_prefix IS 'First five digits of the zip code (CEP). Not unique: a prefix appears once per coordinate pair.';
COMMENT ON COLUMN reference.geolocation.latitude IS 'Latitude in decimal degrees.';
COMMENT ON COLUMN reference.geolocation.longitude IS 'Longitude in decimal degrees.';
COMMENT ON COLUMN reference.geolocation.city IS 'City name.';
COMMENT ON COLUMN reference.geolocation.state IS 'Two-letter Brazilian state code (UF).';

COMMENT ON TABLE crm.customers IS 'One row per order-level customer record. Source: olist_customers_dataset.csv.';
COMMENT ON COLUMN crm.customers.customer_id IS 'Customer key for a single order: every order has its own customer_id. Referenced by sales.orders.customer_id.';
COMMENT ON COLUMN crm.customers.customer_unique_id IS 'Identifies the same person across orders. Use it to count unique customers or repeat purchases.';
COMMENT ON COLUMN crm.customers.zip_code_prefix IS 'First five digits of the customer zip code (CEP).';
COMMENT ON COLUMN crm.customers.city IS 'Customer city.';
COMMENT ON COLUMN crm.customers.state IS 'Customer state code (UF).';

COMMENT ON TABLE catalog.category_translations IS 'Product category names in Portuguese and English. Source: product_category_name_translation.csv.';
COMMENT ON COLUMN catalog.category_translations.category_name IS 'Category name in Portuguese, as used in catalog.products.category_name.';
COMMENT ON COLUMN catalog.category_translations.category_name_english IS 'Category name in English.';

COMMENT ON TABLE catalog.products IS 'Products sold on the marketplace. Source: olist_products_dataset.csv.';
COMMENT ON COLUMN catalog.products.product_id IS 'Product key.';
COMMENT ON COLUMN catalog.products.category_name IS 'Category name in Portuguese. Can be null, and some categories have no row in catalog.category_translations, so there is no foreign key.';
COMMENT ON COLUMN catalog.products.name_length IS 'Number of characters in the product name.';
COMMENT ON COLUMN catalog.products.description_length IS 'Number of characters in the product description.';
COMMENT ON COLUMN catalog.products.photos_qty IS 'Number of published product photos.';
COMMENT ON COLUMN catalog.products.weight_g IS 'Product weight in grams.';
COMMENT ON COLUMN catalog.products.length_cm IS 'Product length in centimeters.';
COMMENT ON COLUMN catalog.products.height_cm IS 'Product height in centimeters.';
COMMENT ON COLUMN catalog.products.width_cm IS 'Product width in centimeters.';

COMMENT ON TABLE marketplace.sellers IS 'Sellers that fulfilled orders. Source: olist_sellers_dataset.csv.';
COMMENT ON COLUMN marketplace.sellers.seller_id IS 'Seller key.';
COMMENT ON COLUMN marketplace.sellers.zip_code_prefix IS 'First five digits of the seller zip code (CEP).';
COMMENT ON COLUMN marketplace.sellers.city IS 'Seller city.';
COMMENT ON COLUMN marketplace.sellers.state IS 'Seller state code (UF).';

COMMENT ON TABLE sales.orders IS 'One row per order. Source: olist_orders_dataset.csv.';
COMMENT ON COLUMN sales.orders.order_id IS 'Order key.';
COMMENT ON COLUMN sales.orders.customer_id IS 'Customer record for this order. References crm.customers.';
COMMENT ON COLUMN sales.orders.order_status IS 'Order status: created, approved, invoiced, processing, shipped, delivered, unavailable or canceled.';
COMMENT ON COLUMN sales.orders.purchase_timestamp IS 'When the customer placed the order.';
COMMENT ON COLUMN sales.orders.approved_at IS 'When the payment was approved.';
COMMENT ON COLUMN sales.orders.delivered_carrier_date IS 'When the order was handed to the logistics partner.';
COMMENT ON COLUMN sales.orders.delivered_customer_date IS 'When the order was delivered to the customer.';
COMMENT ON COLUMN sales.orders.estimated_delivery_date IS 'Delivery date estimate shown to the customer at purchase.';

COMMENT ON TABLE sales.order_items IS 'Items in each order, one row per unit: three units of a product are three rows. Source: olist_order_items_dataset.csv.';
COMMENT ON COLUMN sales.order_items.order_id IS 'Order the item belongs to. References sales.orders.';
COMMENT ON COLUMN sales.order_items.order_item_id IS 'Sequential number of the item within the order, starting at 1.';
COMMENT ON COLUMN sales.order_items.product_id IS 'Product sold. References catalog.products.';
COMMENT ON COLUMN sales.order_items.seller_id IS 'Seller that fulfilled the item. References marketplace.sellers.';
COMMENT ON COLUMN sales.order_items.shipping_limit_date IS 'Deadline for the seller to hand the item to the logistics partner.';
COMMENT ON COLUMN sales.order_items.price IS 'Item price in BRL.';
COMMENT ON COLUMN sales.order_items.freight_value IS 'Freight charged for the item in BRL. When an order has several items, the order freight is split across them.';

COMMENT ON TABLE sales.order_reviews IS 'Customer satisfaction survey answers. Source: olist_order_reviews_dataset.csv.';
COMMENT ON COLUMN sales.order_reviews.id IS 'Surrogate key generated on load, because review_id is not unique.';
COMMENT ON COLUMN sales.order_reviews.review_id IS 'Review identifier from the source. Not unique: the same review can be linked to several orders.';
COMMENT ON COLUMN sales.order_reviews.order_id IS 'Reviewed order. References sales.orders.';
COMMENT ON COLUMN sales.order_reviews.review_score IS 'Satisfaction score from 1 to 5.';
COMMENT ON COLUMN sales.order_reviews.comment_title IS 'Review title in Portuguese. Mostly null.';
COMMENT ON COLUMN sales.order_reviews.comment_message IS 'Review text in Portuguese. Often null.';
COMMENT ON COLUMN sales.order_reviews.creation_date IS 'When the survey was sent to the customer.';
COMMENT ON COLUMN sales.order_reviews.answer_timestamp IS 'When the customer answered the survey.';

COMMENT ON TABLE billing.order_payments IS 'Payments for each order. An order paid with several methods has one row per payment. Source: olist_order_payments_dataset.csv.';
COMMENT ON COLUMN billing.order_payments.order_id IS 'Paid order. References sales.orders.';
COMMENT ON COLUMN billing.order_payments.payment_sequential IS 'Sequence of the payment within the order, starting at 1.';
COMMENT ON COLUMN billing.order_payments.payment_type IS 'Payment method: credit_card, boleto, voucher, debit_card or not_defined.';
COMMENT ON COLUMN billing.order_payments.payment_installments IS 'Number of installments chosen by the customer.';
COMMENT ON COLUMN billing.order_payments.payment_value IS 'Payment amount in BRL.';
