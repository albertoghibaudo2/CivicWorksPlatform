CREATE TABLE IF NOT EXISTS locality_demographics (
    codgl VARCHAR(50) PRIMARY KEY,
    province_name VARCHAR(100),
    city_name VARCHAR(255),
    total_population INT,
    housing_units INT,
    approval_threshold DOUBLE DEFAULT 0.05
);
