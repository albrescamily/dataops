-- Expected counts for the original Olist CSV release.
WITH counts AS (
SELECT 'reference.geolocation' AS table_name, COUNT(*) AS actual_rows, 1000163::bigint AS expected_rows FROM reference.geolocation
UNION ALL
SELECT 'crm.customers' AS table_name, COUNT(*) AS actual_rows, 99441::bigint AS expected_rows FROM crm.customers
UNION ALL
SELECT 'catalog.category_translations' AS table_name, COUNT(*) AS actual_rows, 71::bigint AS expected_rows FROM catalog.category_translations
UNION ALL
SELECT 'catalog.products' AS table_name, COUNT(*) AS actual_rows, 32951::bigint AS expected_rows FROM catalog.products
UNION ALL
SELECT 'marketplace.sellers' AS table_name, COUNT(*) AS actual_rows, 3095::bigint AS expected_rows FROM marketplace.sellers
UNION ALL
SELECT 'sales.orders' AS table_name, COUNT(*) AS actual_rows, 99441::bigint AS expected_rows FROM sales.orders
UNION ALL
SELECT 'sales.order_items' AS table_name, COUNT(*) AS actual_rows, 112650::bigint AS expected_rows FROM sales.order_items
UNION ALL
SELECT 'sales.order_reviews' AS table_name, COUNT(*) AS actual_rows, 99224::bigint AS expected_rows FROM sales.order_reviews
UNION ALL
SELECT 'billing.order_payments' AS table_name, COUNT(*) AS actual_rows, 103886::bigint AS expected_rows FROM billing.order_payments
)
SELECT *, actual_rows = expected_rows AS passed FROM counts ORDER BY table_name;

DO $$
DECLARE
    item RECORD;
BEGIN
    FOR item IN
SELECT 'reference.geolocation' AS table_name, COUNT(*) AS actual_rows, 1000163::bigint AS expected_rows FROM reference.geolocation
UNION ALL
SELECT 'crm.customers' AS table_name, COUNT(*) AS actual_rows, 99441::bigint AS expected_rows FROM crm.customers
UNION ALL
SELECT 'catalog.category_translations' AS table_name, COUNT(*) AS actual_rows, 71::bigint AS expected_rows FROM catalog.category_translations
UNION ALL
SELECT 'catalog.products' AS table_name, COUNT(*) AS actual_rows, 32951::bigint AS expected_rows FROM catalog.products
UNION ALL
SELECT 'marketplace.sellers' AS table_name, COUNT(*) AS actual_rows, 3095::bigint AS expected_rows FROM marketplace.sellers
UNION ALL
SELECT 'sales.orders' AS table_name, COUNT(*) AS actual_rows, 99441::bigint AS expected_rows FROM sales.orders
UNION ALL
SELECT 'sales.order_items' AS table_name, COUNT(*) AS actual_rows, 112650::bigint AS expected_rows FROM sales.order_items
UNION ALL
SELECT 'sales.order_reviews' AS table_name, COUNT(*) AS actual_rows, 99224::bigint AS expected_rows FROM sales.order_reviews
UNION ALL
SELECT 'billing.order_payments' AS table_name, COUNT(*) AS actual_rows, 103886::bigint AS expected_rows FROM billing.order_payments
    LOOP
        IF item.actual_rows <> item.expected_rows THEN
            RAISE EXCEPTION 'Unexpected row count for %: got %, expected %', item.table_name, item.actual_rows, item.expected_rows;
        END IF;
    END LOOP;
END $$;
