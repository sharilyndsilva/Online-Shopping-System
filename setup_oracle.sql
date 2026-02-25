-- Oracle Database Setup for Online Shop
-- Execute this script in SQL*Plus or Oracle SQL Developer

-- Drop tables if they exist (in reverse order of dependencies)
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE reviews CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE address CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE wishlist CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE order_items CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE orders CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE cart_items CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE cart CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE products CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE categories CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE shop_users CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/

-- Users Table
CREATE TABLE shop_users (
  user_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  full_name VARCHAR2(100),
  email_id VARCHAR2(100) UNIQUE,
  password VARCHAR2(100),
  phone_no VARCHAR2(15)
);

-- Categories Table
CREATE TABLE categories (
  category_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  category_name VARCHAR2(100)
);

-- Products Table
CREATE TABLE products (
  product_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  p_name VARCHAR2(100),
  brand VARCHAR2(50),
  price NUMBER(10,2),
  details VARCHAR2(4000),
  category_id NUMBER,
  CONSTRAINT fk_category FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- Cart Table
CREATE TABLE cart (
  cart_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id NUMBER,
  CONSTRAINT fk_cart_user FOREIGN KEY (user_id) REFERENCES shop_users(user_id)
);

-- Cart Items Table
CREATE TABLE cart_items (
  cart_item_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  cart_id NUMBER,
  product_id NUMBER,
  quantity NUMBER,
  CONSTRAINT fk_item_cart FOREIGN KEY (cart_id) REFERENCES cart(cart_id),
  CONSTRAINT fk_item_product FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Orders Table
CREATE TABLE orders (
  order_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id NUMBER,
  order_date DATE,
  total_amount NUMBER(10,2),
  CONSTRAINT fk_order_user FOREIGN KEY (user_id) REFERENCES shop_users(user_id)
);

-- Order Items Table
CREATE TABLE order_items (
  order_item_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id NUMBER,
  product_id NUMBER,
  quantity NUMBER,
  price NUMBER(10,2),
  CONSTRAINT fk_oi_order FOREIGN KEY (order_id) REFERENCES orders(order_id),
  CONSTRAINT fk_oi_product FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Wishlist Table
CREATE TABLE wishlist (
  wishlist_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id NUMBER,
  product_id NUMBER,
  CONSTRAINT uk_wishlist UNIQUE(user_id, product_id),
  CONSTRAINT fk_wl_user FOREIGN KEY (user_id) REFERENCES shop_users(user_id),
  CONSTRAINT fk_wl_product FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Address Table
CREATE TABLE address (
  address_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id NUMBER,
  city VARCHAR2(50),
  state VARCHAR2(50),
  country VARCHAR2(50),
  pincode VARCHAR2(10),
  CONSTRAINT fk_addr_user FOREIGN KEY (user_id) REFERENCES shop_users(user_id)
);

-- Reviews Table
CREATE TABLE reviews (
  review_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id NUMBER,
  product_id NUMBER,
  rating NUMBER,
  review_text CLOB,
  CONSTRAINT fk_rev_user FOREIGN KEY (user_id) REFERENCES shop_users(user_id),
  CONSTRAINT fk_rev_product FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Sample Data
INSERT INTO categories (category_name) VALUES ('Electronics');
INSERT INTO categories (category_name) VALUES ('Clothing');
INSERT INTO categories (category_name) VALUES ('Books');

INSERT INTO products (p_name, brand, price, details, category_id) VALUES ('Smartphone', 'Samsung', 15000, 'Android phone', 1);
INSERT INTO products (p_name, brand, price, details, category_id) VALUES ('T-Shirt', 'Nike', 1200, 'Cotton t-shirt', 2);
INSERT INTO products (p_name, brand, price, details, category_id) VALUES ('DBMS Book', 'Pearson', 650, 'Database concepts', 3);
INSERT INTO products (p_name, brand, price, details, category_id) VALUES ('Headphones', 'Boat', 1800, 'Wireless Bluetooth headphones', 1);
INSERT INTO products (p_name, brand, price, details, category_id) VALUES ('Jeans', 'Levis', 2800, 'Slim fit denim jeans', 2);
INSERT INTO products (p_name, brand, price, details, category_id) VALUES ('Java Programming Book', 'OReilly', 950, 'Java fundamentals', 3);

INSERT INTO shop_users (full_name, email_id, password, phone_no) VALUES ('Alice Brown', 'alice@gmail.com', 'alice123', '9876543210');
INSERT INTO shop_users (full_name, email_id, password, phone_no) VALUES ('Bob Smith', 'bob@gmail.com', 'bob123', '9123456780');

COMMIT;
