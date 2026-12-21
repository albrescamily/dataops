# Source database schema

The Olist source database has six schemas, one per business domain, and nine tables. The diagram shows tables, keys and relationships; the sections below describe every column.

The same descriptions are stored in the database as comments by [`migrations/008_comment_schemas_and_tables.sql`](migrations/008_comment_schemas_and_tables.sql), so they also appear in pgAdmin and in `psql` (`\dn+`, `\dt+ sales.*`, `\d+ sales.orders`).

## Schemas

| Schema | Description | Tables |
|---|---|---|
| `reference` | Reference data shared across domains. | `geolocation` |
| `crm` | Customers who placed orders. | `customers` |
| `catalog` | Products and product categories. | `products`, `category_translations` |
| `marketplace` | Sellers that fulfill orders on the marketplace. | `sellers` |
| `sales` | Orders, order items and customer reviews. | `orders`, `order_items`, `order_reviews` |
| `billing` | Order payments. | `order_payments` |

## Entity-relationship diagram

Solid lines are foreign keys. Dashed lines are joins the model allows but does not enforce with a foreign key.

```mermaid
erDiagram
    geolocation["reference.geolocation"] {
        bigint id PK
        varchar(5) zip_code_prefix
        double_precision latitude
        double_precision longitude
        text city
        char(2) state
    }
    customers["crm.customers"] {
        varchar(32) customer_id PK
        varchar(32) customer_unique_id
        varchar(5) zip_code_prefix
        text city
        char(2) state
    }
    category_translations["catalog.category_translations"] {
        text category_name PK
        text category_name_english
    }
    products["catalog.products"] {
        varchar(32) product_id PK
        text category_name
        integer name_length
        integer description_length
        integer photos_qty
        numeric weight_g
        numeric length_cm
        numeric height_cm
        numeric width_cm
    }
    sellers["marketplace.sellers"] {
        varchar(32) seller_id PK
        varchar(5) zip_code_prefix
        text city
        char(2) state
    }
    orders["sales.orders"] {
        varchar(32) order_id PK
        varchar(32) customer_id FK
        text order_status
        timestamp purchase_timestamp
        timestamp approved_at
        timestamp delivered_carrier_date
        timestamp delivered_customer_date
        timestamp estimated_delivery_date
    }
    order_items["sales.order_items"] {
        varchar(32) order_id PK, FK
        integer order_item_id PK
        varchar(32) product_id FK
        varchar(32) seller_id FK
        timestamp shipping_limit_date
        numeric price
        numeric freight_value
    }
    order_reviews["sales.order_reviews"] {
        bigint id PK
        varchar(32) review_id
        varchar(32) order_id FK
        smallint review_score
        text comment_title
        text comment_message
        timestamp creation_date
        timestamp answer_timestamp
    }
    order_payments["billing.order_payments"] {
        varchar(32) order_id PK, FK
        integer payment_sequential PK
        text payment_type
        integer payment_installments
        numeric payment_value
    }

    customers ||--o{ orders : places
    orders ||--o{ order_items : contains
    products ||--o{ order_items : "sold as"
    sellers ||--o{ order_items : fulfills
    orders ||--o{ order_reviews : "reviewed in"
    orders ||--o{ order_payments : "paid by"
    category_translations |o..o{ products : "translates (no FK)"
    geolocation }o..o{ customers : "zip_code_prefix (no FK)"
    geolocation }o..o{ sellers : "zip_code_prefix (no FK)"
```

## Tables

### `reference.geolocation`

Brazilian zip code prefixes with coordinates. Source: `olist_geolocation_dataset.csv`.

| Column | Type | Key | Description |
|---|---|---|---|
| `id` | `bigint` identity | PK | Surrogate key generated on load; the source file has no key. |
| `zip_code_prefix` | `varchar(5)` | | First five digits of the zip code (CEP). Not unique: a prefix appears once per coordinate pair. |
| `latitude` | `double precision` | | Latitude in decimal degrees. |
| `longitude` | `double precision` | | Longitude in decimal degrees. |
| `city` | `text` | | City name. |
| `state` | `char(2)` | | Two-letter Brazilian state code (UF). |

### `crm.customers`

One row per order-level customer record. Source: `olist_customers_dataset.csv`.

| Column | Type | Key | Description |
|---|---|---|---|
| `customer_id` | `varchar(32)` | PK | Customer key for a single order: every order has its own `customer_id`. Referenced by `sales.orders.customer_id`. |
| `customer_unique_id` | `varchar(32)` | | Identifies the same person across orders. Use it to count unique customers or repeat purchases. |
| `zip_code_prefix` | `varchar(5)` | | First five digits of the customer zip code (CEP). |
| `city` | `text` | | Customer city. |
| `state` | `char(2)` | | Customer state code (UF). |

### `catalog.category_translations`

Product category names in Portuguese and English. Source: `product_category_name_translation.csv`.

| Column | Type | Key | Description |
|---|---|---|---|
| `category_name` | `text` | PK | Category name in Portuguese, as used in `catalog.products.category_name`. |
| `category_name_english` | `text` | | Category name in English. |

### `catalog.products`

Products sold on the marketplace. Source: `olist_products_dataset.csv`.

| Column | Type | Key | Description |
|---|---|---|---|
| `product_id` | `varchar(32)` | PK | Product key. |
| `category_name` | `text` | | Category name in Portuguese. Can be null, and some categories have no row in `catalog.category_translations`, so there is no foreign key. |
| `name_length` | `integer` | | Number of characters in the product name. |
| `description_length` | `integer` | | Number of characters in the product description. |
| `photos_qty` | `integer` | | Number of published product photos. |
| `weight_g` | `numeric` | | Product weight in grams. |
| `length_cm` | `numeric` | | Product length in centimeters. |
| `height_cm` | `numeric` | | Product height in centimeters. |
| `width_cm` | `numeric` | | Product width in centimeters. |

### `marketplace.sellers`

Sellers that fulfilled orders. Source: `olist_sellers_dataset.csv`.

| Column | Type | Key | Description |
|---|---|---|---|
| `seller_id` | `varchar(32)` | PK | Seller key. |
| `zip_code_prefix` | `varchar(5)` | | First five digits of the seller zip code (CEP). |
| `city` | `text` | | Seller city. |
| `state` | `char(2)` | | Seller state code (UF). |

### `sales.orders`

One row per order. Source: `olist_orders_dataset.csv`.

| Column | Type | Key | Description |
|---|---|---|---|
| `order_id` | `varchar(32)` | PK | Order key. |
| `customer_id` | `varchar(32)` | FK → `crm.customers` | Customer record for this order. |
| `order_status` | `text` | | Order status: `created`, `approved`, `invoiced`, `processing`, `shipped`, `delivered`, `unavailable` or `canceled`. |
| `purchase_timestamp` | `timestamp` | | When the customer placed the order. |
| `approved_at` | `timestamp` | | When the payment was approved. |
| `delivered_carrier_date` | `timestamp` | | When the order was handed to the logistics partner. |
| `delivered_customer_date` | `timestamp` | | When the order was delivered to the customer. |
| `estimated_delivery_date` | `timestamp` | | Delivery date estimate shown to the customer at purchase. |

### `sales.order_items`

Items in each order, one row per unit: three units of a product are three rows. Source: `olist_order_items_dataset.csv`.

| Column | Type | Key | Description |
|---|---|---|---|
| `order_id` | `varchar(32)` | PK, FK → `sales.orders` | Order the item belongs to. |
| `order_item_id` | `integer` | PK | Sequential number of the item within the order, starting at 1. |
| `product_id` | `varchar(32)` | FK → `catalog.products` | Product sold. |
| `seller_id` | `varchar(32)` | FK → `marketplace.sellers` | Seller that fulfilled the item. |
| `shipping_limit_date` | `timestamp` | | Deadline for the seller to hand the item to the logistics partner. |
| `price` | `numeric(12,2)` | | Item price in BRL. |
| `freight_value` | `numeric(12,2)` | | Freight charged for the item in BRL. When an order has several items, the order freight is split across them. |

### `sales.order_reviews`

Customer satisfaction survey answers. Source: `olist_order_reviews_dataset.csv`.

| Column | Type | Key | Description |
|---|---|---|---|
| `id` | `bigint` identity | PK | Surrogate key generated on load, because `review_id` is not unique. |
| `review_id` | `varchar(32)` | | Review identifier from the source. Not unique: the same review can be linked to several orders. |
| `order_id` | `varchar(32)` | FK → `sales.orders` | Reviewed order. |
| `review_score` | `smallint` | | Satisfaction score from 1 to 5. |
| `comment_title` | `text` | | Review title in Portuguese. Mostly null. |
| `comment_message` | `text` | | Review text in Portuguese. Often null. |
| `creation_date` | `timestamp` | | When the survey was sent to the customer. |
| `answer_timestamp` | `timestamp` | | When the customer answered the survey. |

### `billing.order_payments`

Payments for each order. An order paid with several methods has one row per payment. Source: `olist_order_payments_dataset.csv`.

| Column | Type | Key | Description |
|---|---|---|---|
| `order_id` | `varchar(32)` | PK, FK → `sales.orders` | Paid order. |
| `payment_sequential` | `integer` | PK | Sequence of the payment within the order, starting at 1. |
| `payment_type` | `text` | | Payment method: `credit_card`, `boleto`, `voucher`, `debit_card` or `not_defined`. |
| `payment_installments` | `integer` | | Number of installments chosen by the customer. |
| `payment_value` | `numeric(12,2)` | | Payment amount in BRL. |
