-- db-init/init.sql

-- Buat tipe ENUM kustom sesuai spesifikasi
CREATE TYPE user_role AS ENUM ('BUYER', 'SELLER');
CREATE TYPE order_status AS ENUM ('waiting_approval', 'approved', 'rejected', 'on_delivery', 'received');

-- Tabel User [cite: 84]
CREATE TABLE IF NOT EXISTS Users (
    user_id SERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL, -- Di aplikasi nyata, ini HARUS di-hash
    role user_role NOT NULL,
    name VARCHAR(255) NOT NULL,
    address TEXT,
    balance INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Tabel Store [cite: 87]
CREATE TABLE IF NOT EXISTS Store (
    store_id SERIAL PRIMARY KEY,
    user_id INT UNIQUE NOT NULL,
    store_name VARCHAR(255) UNIQUE NOT NULL,
    store_description TEXT,
    store_logo_path VARCHAR(255),
    balance INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

-- Tabel Product [cite: 89, 91]
CREATE TABLE IF NOT EXISTS Product (
    product_id SERIAL PRIMARY KEY,
    store_id INT NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    description TEXT,
    price INT NOT NULL CHECK (price >= 0),
    stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
    main_image_path VARCHAR(255),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL, -- Untuk soft delete
    FOREIGN KEY (store_id) REFERENCES Store(store_id)
);

-- Tabel Cart_Item [cite: 93]
CREATE TABLE IF NOT EXISTS Cart_Item (
    cart_item_id SERIAL PRIMARY KEY,
    buyer_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (buyer_id) REFERENCES Users(user_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

-- Tabel Category [cite: 96]
CREATE TABLE IF NOT EXISTS Category (
    category_id SERIAL PRIMARY KEY,
    name VARCHAR(255) UNIQUE NOT NULL
);

-- Tabel Category_Item (Tabel penghubung Many-to-Many) [cite: 98]
CREATE TABLE IF NOT EXISTS Category_Item (
    category_id INT NOT NULL,
    product_id INT NOT NULL,
    PRIMARY KEY (category_id, product_id), -- Composite primary key
    FOREIGN KEY (category_id) REFERENCES Category(category_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE CASCADE
);

-- Tabel Order [cite: 102]
-- Kita gunakan "Order" (dengan tanda kutip) karena ORDER adalah kata kunci di SQL
CREATE TABLE IF NOT EXISTS "Order" (
    order_id SERIAL PRIMARY KEY,
    buyer_id INT NOT NULL,
    store_id INT NOT NULL,
    total_price INT NOT NULL CHECK (total_price >= 0),
    shipping_address TEXT NOT NULL,
    status order_status NOT NULL DEFAULT 'waiting_approval',
    reject_reason TEXT NULL,
    confirmed_at TIMESTAMP NULL,
    delivery_time TIMESTAMP NULL,
    received_at TIMESTAMP NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (buyer_id) REFERENCES Users(user_id),
    FOREIGN KEY (store_id) REFERENCES Store(store_id)
);

-- Tabel Order_Items [cite: 114, 116]
CREATE TABLE IF NOT EXISTS Order_Items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    price_at_order INT NOT NULL, -- Harga saat checkout
    subtotal INT NOT NULL,
    FOREIGN KEY (order_id) REFERENCES "Order"(order_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

---
--- DATA DUMMY (SEEDING)
---

-- 1. Seed Categories (Wajib sesuai spek )
INSERT INTO Category (name) VALUES
('Elektronik'),
('Pakaian'),
('Makanan & Minuman'),
('Mainan & Hobi'),
('Otomotif');

-- 2. Buat 1 Buyer dan 1 Seller
-- (Catatan: di dunia nyata, password ini harus di-hash!)
INSERT INTO Users (email, password, role, name, address, balance) VALUES
('buyer1@nimon.com', 'password123', 'BUYER', 'Nimon Si Pembeli', 'Jalan Pisang No. 1', 500000),
('seller1@nimon.com', 'password123', 'SELLER', 'Nimon Si Penjual', 'Jalan Nanas No. 2', 0);

-- 3. Buat 1 Store untuk si Seller
-- (Ambil user_id dari seller1@nimon.com, yaitu 2)
INSERT INTO Store (user_id, store_name, store_description, balance) VALUES
(2, 'Toko Pisang Jaya', 'Menjual segala jenis pisang dan aksesorisnya. <b>Terbaik!</b>', 0);

-- 4. Buat beberapa Produk untuk Toko Pisang Jaya
-- (Ambil store_id dari Toko Pisang Jaya, yaitu 1)
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES
(1, 'Pisang Emas', 'Pisang emas murni, manis dan legit.', 15000, 100, '/images/pisang-emas.jpg'),
(1, 'Topi Bentuk Pisang', 'Topi unik untuk pesta.', 45000, 30, '/images/topi-pisang.jpg'),
(1, 'Jus Pisang Segar', 'Dibuat dari pisang pilihan.', 10000, 50, '/images/jus-pisang.jpg');

-- 5. Hubungkan Produk dengan Kategori
-- Produk 1 (Pisang Emas) -> Kategori 3 (Makanan & Minuman)
-- Produk 2 (Topi Pisang) -> Kategori 2 (Pakaian)
-- Produk 3 (Jus Pisang) -> Kategori 3 (Makanan & Minuman)
INSERT INTO Category_Item (product_id, category_id) VALUES
(1, 3),
(2, 2),
(3, 3);