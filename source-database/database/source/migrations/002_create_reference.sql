CREATE TABLE reference.geolocation (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    zip_code_prefix VARCHAR(5),
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    city TEXT,
    state CHAR(2)
);
