CREATE TABLE catalog.category_translations (
    category_name TEXT PRIMARY KEY,
    category_name_english TEXT
);
CREATE TABLE catalog.products (
    product_id VARCHAR(32) PRIMARY KEY,
    category_name TEXT,
    name_length INTEGER,
    description_length INTEGER,
    photos_qty INTEGER,
    weight_g NUMERIC,
    length_cm NUMERIC,
    height_cm NUMERIC,
    width_cm NUMERIC
);
-- No FK to category_translations: some categories may not have a translation.
