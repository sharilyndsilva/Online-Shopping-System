-- Database Setup for Online Shop

CREATE DATABASE IF NOT EXISTS online_shop;
USE online_shop;

-- User Table
CREATE TABLE user (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(100),
  email_id VARCHAR(100) UNIQUE,
  password VARCHAR(100),
  phone_no VARCHAR(15)
);

-- Categories Table
CREATE TABLE categories (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  category_name VARCHAR(100)
);

-- Products Table
CREATE TABLE products (
  product_id INT AUTO_INCREMENT PRIMARY KEY,
  p_name VARCHAR(100),
  brand VARCHAR(50),
  price DECIMAL(10,2),
  details TEXT,
  category_id INT,
  FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- Cart Table
CREATE TABLE cart (
  cart_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT,
  FOREIGN KEY (user_id) REFERENCES user(user_id)
);

-- Cart Items Table
CREATE TABLE cart_item (
  cart_item_id INT AUTO_INCREMENT PRIMARY KEY,
  cart_id INT,
  product_id INT,
  quantity INT,
  FOREIGN KEY (cart_id) REFERENCES cart(cart_id),
  FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Orders Table
CREATE TABLE orders (
  order_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT,
  order_date DATE,
  total_amount DECIMAL(10,2),
  FOREIGN KEY (user_id) REFERENCES user(user_id)
);

-- Order Items Table
CREATE TABLE order_items (
  order_item_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT,
  product_id INT,
  quantity INT,
  price DECIMAL(10,2),
  FOREIGN KEY (order_id) REFERENCES orders(order_id),
  FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Wishlist Table
CREATE TABLE wishlist (
  wishlist_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT,
  product_id INT,
  UNIQUE(user_id, product_id),
  FOREIGN KEY (user_id) REFERENCES user(user_id),
  FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Address Table
CREATE TABLE address (
  address_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT,
  city VARCHAR(50),
  state VARCHAR(50),
  country VARCHAR(50),
  pincode VARCHAR(10),
  FOREIGN KEY (user_id) REFERENCES user(user_id)
);

-- Reviews Table
CREATE TABLE reviews (
  review_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT,
  product_id INT,
  rating INT,
  review_text TEXT,
  FOREIGN KEY (user_id) REFERENCES user(user_id),
  FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Sample Data
INSERT INTO categories (category_name) VALUES ('Electronics'), ('Clothing'), ('Books');

INSERT INTO products (p_name, brand, price, details, category_id) VALUES
('Smartphone', 'Samsung', 15000, 'Android phone', 1),
('T-Shirt', 'Nike', 1200, 'Cotton t-shirt', 2),
('DBMS Book', 'Pearson', 650, 'Database concepts', 3),
('Headphones', 'Boat', 1800, 'Wireless Bluetooth headphones', 1),
('Jeans', 'Levis', 2800, 'Slim fit denim jeans', 2),
('Java Programming Book', 'OReilly', 950, 'Java fundamentals', 3);

INSERT INTO user (full_name, email_id, password, phone_no) VALUES 
('Alice Brown', 'alice@gmail.com', 'alice123', '9876543210'),
('Bob Smith', 'bob@gmail.com', 'bob123', '9123456780');
