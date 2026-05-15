CREATE DATABASE IF NOT EXISTS vendor_db;

USE vendor_db;

DROP TABLE IF EXISTS users;
CREATE TABLE users (
    id VARCHAR(36) PRIMARY KEY,
    firstName VARCHAR(100) NOT NULL,
    lastName VARCHAR(100) NOT NULL,
    profilePictureURL TEXT,
    email VARCHAR(150) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    phoneNumber VARCHAR(20),
    countryCode VARCHAR(10),
    role VARCHAR(20) DEFAULT 'vendor',
    active BOOLEAN DEFAULT TRUE,
    appIdentifier VARCHAR(20),
    subscriptionPlanId VARCHAR(36),
    subscriptionExpiryDate DATETIME,
    vendorID VARCHAR(36),
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DROP TABLE IF EXISTS subscription_history;
CREATE TABLE subscription_history (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    plan_id VARCHAR(36) NOT NULL,
    payment_type VARCHAR(50) NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    expiry_date DATETIME,
    transaction_id VARCHAR(100),
    status VARCHAR(20) DEFAULT 'success',
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

DROP TABLE IF EXISTS wallet_transactions;
CREATE TABLE wallet_transactions (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    payment_method VARCHAR(50),
    is_topup BOOLEAN DEFAULT FALSE,
    order_id VARCHAR(36),
    subscription_id VARCHAR(36),
    transaction_id VARCHAR(100),
    payment_status VARCHAR(20),
    date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    note TEXT,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

DROP TABLE IF EXISTS vendors;
CREATE TABLE vendors (
    id VARCHAR(36) PRIMARY KEY,
    author VARCHAR(36) NOT NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    location TEXT,
    latitude DOUBLE,
    longitude DOUBLE,
    phonenumber VARCHAR(20),
    categoryID TEXT, -- JSON array of IDs
    photos TEXT, -- JSON array of URLs
    zoneId VARCHAR(36),
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (author) REFERENCES users(id)
);

DROP TABLE IF EXISTS vendor_categories;
CREATE TABLE vendor_categories (
    id VARCHAR(36) PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    photo TEXT,
    publish BOOLEAN DEFAULT TRUE
);

-- Insert Grocery-related Categories
INSERT INTO vendor_categories (id, title, photo, publish) VALUES
('cat-fruits', 'Fruits & Vegetables', 'https://example.com/fruits.png', TRUE),
('cat-dairy', 'Dairy & Eggs', 'https://example.com/dairy.png', TRUE),
('cat-bakery', 'Bakery', 'https://example.com/bakery.png', TRUE),
('cat-meat', 'Meat & Seafood', 'https://example.com/meat.png', TRUE),
('cat-beverages', 'Beverages', 'https://example.com/beverages.png', TRUE),
('cat-snacks', 'Snacks & Biscuits', 'https://example.com/snacks.png', TRUE);

DROP TABLE IF EXISTS zones;
CREATE TABLE zones (
    id VARCHAR(36) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    area TEXT, -- JSON array of coordinates
    publish BOOLEAN DEFAULT TRUE
);

-- Insert Requested Zones
INSERT INTO zones (id, name, area, publish) VALUES
('zone-local', 'Local', '[{"latitude": 23.8103, "longitude": 90.4125}]', TRUE),
('zone-nationwide', 'Nationwide', '[{"latitude": 23.6850, "longitude": 90.3563}]', TRUE);

DROP TABLE IF EXISTS subscription_plans;
CREATE TABLE subscription_plans (
    id VARCHAR(36) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    expiryDay VARCHAR(10) NOT NULL, -- e.g., '30' for 30 days, '-1' for unlimited
    itemLimit VARCHAR(10) NOT NULL, -- Product limit PER SHOP
    orderLimit VARCHAR(10) NOT NULL, -- Total Shop limit for vendor
    description TEXT,
    isEnable BOOLEAN DEFAULT TRUE,
    type VARCHAR(20) DEFAULT 'paid' -- 'free', 'paid'
);

-- Insert updated default plans with shop and product limitations
INSERT INTO subscription_plans (id, name, price, expiryDay, itemLimit, orderLimit, description, type) VALUES
('basic-plan-id', 'Basic', 10.00, '30', '10', '1', 'Starter plan with 10 products per shop and 1 shop limit.', 'paid'),
('pro-plan-id', 'Professional', 50.00, '30', '100', '5', 'Perfect for growing businesses. 100 products per shop and 5 shop limit.', 'paid'),
('enterprise-plan-id', 'Enterprise', 200.00, '365', '-1', '-1', 'Unlimited products per shop and unlimited shops for a full year.', 'paid'),
('free-trial-id', 'Trial', 0.00, '7', '5', '1', '7 days free trial. 5 products per shop and 1 shop limit.', 'free');

DROP TABLE IF EXISTS products;
CREATE TABLE products (
    id VARCHAR(36) PRIMARY KEY,
    vendorID VARCHAR(36) NOT NULL,
    categoryID VARCHAR(36),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    price DECIMAL(10, 2) NOT NULL,
    disPrice DECIMAL(10, 2) DEFAULT 0,
    quantity INT DEFAULT 0,
    photo TEXT,
    photos TEXT, -- JSON array
    publish BOOLEAN DEFAULT TRUE,
    veg BOOLEAN DEFAULT TRUE,
    nonveg BOOLEAN DEFAULT FALSE,
    calories INT DEFAULT 0,
    grams INT DEFAULT 0,
    proteins INT DEFAULT 0,
    fats INT DEFAULT 0,
    takeawayOption BOOLEAN DEFAULT FALSE,
    itemAttribute TEXT, -- JSON object
    addOnsTitle TEXT, -- JSON array
    addOnsPrice TEXT, -- JSON array
    productSpecification TEXT, -- JSON object
    taxSetting TEXT, -- JSON array
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (vendorID) REFERENCES vendors(id)
);

DROP TABLE IF EXISTS delivery_settings;
CREATE TABLE delivery_settings (
    id INT PRIMARY KEY AUTO_INCREMENT,
    vendor_can_modify BOOLEAN DEFAULT TRUE,
    delivery_charges_per_km DECIMAL(10, 2) DEFAULT 0,
    minimum_delivery_charges DECIMAL(10, 2) DEFAULT 0,
    minimum_delivery_charges_within_km DECIMAL(10, 2) DEFAULT 0
);

INSERT INTO delivery_settings (vendor_can_modify, delivery_charges_per_km, minimum_delivery_charges, minimum_delivery_charges_within_km)
VALUES (TRUE, 2.50, 5.00, 3.00);
