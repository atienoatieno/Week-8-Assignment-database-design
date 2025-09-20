DROP DATABASE IF EXISTS ecommerce_db;
CREATE DATABASE ecommerce_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ecommerce_db;

DROP TABLE IF EXISTS Reviews;
DROP TABLE IF EXISTS Payments;
DROP TABLE IF EXISTS OrderItems;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Addresses;
DROP TABLE IF EXISTS ProductCategories;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Categories;
DROP TABLE IF EXISTS Users;

CREATE TABLE Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE Categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE Products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    sku VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    stock_quantity INT NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 5. Table: productcategories (many-to-many: products <-> categories)
CREATE TABLE ProductCategories (
    product_id INT NOT NULL,
    category_id INT NOT NULL,
    PRIMARY KEY (product_id, category_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Addresses (
    address_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    label VARCHAR(50), -- e.g., "Home", "Work"
    street VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100),
    postal_code VARCHAR(20),
    country VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    shipping_address_id INT, -- optional; FK to Addresses
    order_total DECIMAL(12,2) NOT NULL CHECK (order_total >= 0),
    order_status ENUM('pending','paid','shipped','completed','cancelled') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (shipping_address_id) REFERENCES Addresses(address_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE OrderItems (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL UNIQUE, -- unique enforces 1-to-1 relationship (one payment per order)
    payment_method ENUM('card','paypal','bank_transfer') NOT NULL,
    amount DECIMAL(12,2) NOT NULL CHECK (amount >= 0),
    paid_at TIMESTAMP NULL,
    status ENUM('pending','completed','failed','refunded') DEFAULT 'pending',
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    user_id INT NOT NULL,
    rating TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    title VARCHAR(200),
    body TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES Products(product_id) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) 
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE INDEX idx_products_name ON Products(name);
CREATE INDEX idx_orders_user ON Orders(user_id);
CREATE INDEX idx_reviews_product ON Reviews(product_id);

INSERT INTO Users (first_name, last_name, email, password_hash, phone)
VALUES
('John', 'Doe', 'john.doe@gmail.com', 'hashed_pw_1', '0711000331'),
('Jane', 'Smith', 'jane.smith@gmail.com', 'hashed_pw_2', '0731000082'),
('Emily', 'Clark', 'emily.clara@gmail.com', 'hashed_pw_3', '0744000673');

INSERT INTO Categories (name, description) VALUES
('Electronics', 'Devices and gadgets'),
('Accessories', 'Computer and phone accessories'),
('Mobile', 'Mobile phones and accessories');

INSERT INTO Products (name, sku, description, price, stock_quantity) VALUES
('Laptop Pro 15"', 'LP15-001', 'High performance laptop', 1499.00, 10),
('Wireless Mouse X', 'WMX-100', 'Ergonomic wireless mouse', 29.99, 200),
('Smartphone S', 'SMS-202', 'Modern smartphone with great camera', 799.00, 50),
('Keyboard Mechanical', 'KB-MECH-01', 'RGB mechanical keyboard', 99.50, 120);

INSERT INTO ProductCategories (product_id, category_id)
VALUES
(1, 1), -- Laptop -> Electronics
(2, 2), -- Mouse -> Accessories
(3, 3), -- Smartphone -> Mobile
(2, 1), -- Mouse also in Electronics (example overlap)
(4, 2); -- Keyboard -> Accessories

INSERT INTO Addresses (user_id, label, street, city, state, postal_code, country)
VALUES
(1, 'Home', '123 Main St', 'Nairobi', 'Nairobi County', '00100', 'Kenya'),
(2, 'Home', '45 Market Road', 'Mombasa', 'Mombasa County', '80100', 'Kenya');

INSERT INTO Orders (user_id, shipping_address_id, order_total, order_status)
VALUES (1, 1, 1528.99, 'pending');

INSERT INTO OrderItems (order_id, product_id, quantity, unit_price)
VALUES
(1, 1, 1, 1499.00), -- Laptop
(1, 2, 1, 29.99);   -- Mouse

INSERT INTO Payments (order_id, payment_method, amount, paid_at, status)
VALUES (1, 'card', 1528.99, NOW(), 'completed');

INSERT INTO Reviews (product_id, user_id, rating, title, body)
VALUES (2, 1, 5, 'Great mouse', 'Very comfortable and long battery life.');


