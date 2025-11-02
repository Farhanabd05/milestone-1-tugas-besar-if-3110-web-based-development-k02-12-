-- Dihasilkan oleh Skrip Python Faker --

-- Menghapus tabel lama jika ada --
DROP TABLE IF EXISTS "Order_Items", "Order", "Category_Item", "Category", "Cart_Item", "Product", "Store", "Users" CASCADE;
DROP TYPE IF EXISTS user_role, order_status;

-- Membuat Tipe ENUM --
CREATE TYPE user_role AS ENUM ('BUYER', 'SELLER');
CREATE TYPE order_status AS ENUM ('waiting_approval', 'approved', 'rejected', 'on_delivery', 'received');

-- === MEMBUAT TABEL === --

    CREATE TABLE Users (
        user_id SERIAL PRIMARY KEY, email VARCHAR(255) UNIQUE NOT NULL, password VARCHAR(255) NOT NULL,
        role user_role NOT NULL, name VARCHAR(255) NOT NULL, address TEXT,
        balance INT NOT NULL DEFAULT 0, created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
    );
    

    CREATE TABLE Store (
        store_id SERIAL PRIMARY KEY, user_id INT UNIQUE NOT NULL, store_name VARCHAR(255) UNIQUE NOT NULL,
        store_description TEXT, store_logo_path VARCHAR(255), balance INT NOT NULL DEFAULT 0,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES Users(user_id)
    );
    

        CREATE TABLE Product (
            product_id SERIAL PRIMARY KEY, store_id INT NOT NULL, product_name VARCHAR(255) NOT NULL,
            description TEXT, price INT NOT NULL CHECK (price >= 0), stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
            main_image_path VARCHAR(255), 
            
            tags TEXT[] NULL, -- KOLOM TAG BARU (PostgreSQL Array)
            
            created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, deleted_at TIMESTAMP NULL,
            
            -- KITA UBAH INI: BUKAN LAGI 'GENERATED'
            search_vector tsvector NULL, -- Hanya kolom tsvector biasa
            
            FOREIGN KEY (store_id) REFERENCES Store(store_id)
        );
        

    CREATE OR REPLACE FUNCTION update_product_search_vector()
    RETURNS trigger AS $$
    BEGIN
        -- Ini adalah logika yang sama dengan yang kita punya sebelumnya
        -- 'NEW' mengacu pada baris baru yang akan dimasukkan/diperbarui
        NEW.search_vector :=
            to_tsvector('english',
                COALESCE(NEW.product_name, '') || ' ' ||
                COALESCE(NEW.description, '') || ' ' ||
                COALESCE(array_to_string(NEW.tags, ' '), '')
            );
        RETURN NEW; -- Kembalikan baris baru yang sudah dimodifikasi
    END;
    $$ LANGUAGE plpgsql;
    

    CREATE TRIGGER tsvector_update_trigger
    BEFORE INSERT OR UPDATE ON Product
    FOR EACH ROW EXECUTE FUNCTION update_product_search_vector();
    

    CREATE TABLE Cart_Item (
        cart_item_id SERIAL PRIMARY KEY, buyer_id INT NOT NULL, product_id INT NOT NULL,
        quantity INT NOT NULL CHECK (quantity > 0), created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (buyer_id) REFERENCES Users(user_id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE CASCADE
    );
    

    CREATE TABLE Category (
        category_id SERIAL PRIMARY KEY, name VARCHAR(255) UNIQUE NOT NULL
    );
    

    CREATE TABLE Category_Item (
        category_id INT NOT NULL, product_id INT NOT NULL,
        PRIMARY KEY (category_id, product_id),
        FOREIGN KEY (category_id) REFERENCES Category(category_id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES Product(product_id) ON DELETE CASCADE
    );
    

    CREATE TABLE "Order" (
        order_id SERIAL PRIMARY KEY, buyer_id INT NOT NULL, store_id INT NOT NULL,
        total_price INT NOT NULL CHECK (total_price >= 0), shipping_address TEXT NOT NULL,
        status order_status NOT NULL DEFAULT 'waiting_approval', reject_reason TEXT NULL,
        confirmed_at TIMESTAMP NULL, delivery_time TIMESTAMP NULL, received_at TIMESTAMP NULL,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (buyer_id) REFERENCES Users(user_id),
        FOREIGN KEY (store_id) REFERENCES Store(store_id)
    );
    

    CREATE TABLE Order_Items (
        order_item_id SERIAL PRIMARY KEY, order_id INT NOT NULL, product_id INT NOT NULL,
        quantity INT NOT NULL CHECK (quantity > 0), price_at_order INT NOT NULL, subtotal INT NOT NULL,
        FOREIGN KEY (order_id) REFERENCES "Order"(order_id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES Product(product_id)
    );
    

--- 1. KATEGORI (WAJIB) ---
INSERT INTO Category (name) VALUES ('Elektronik');
INSERT INTO Category (name) VALUES ('Pakaian');
INSERT INTO Category (name) VALUES ('Makanan & Minuman');
INSERT INTO Category (name) VALUES ('Mainan & Hobi');
INSERT INTO Category (name) VALUES ('Otomotif');

--- 2. PENGGUNA (BUYER & SELLER) ---
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer1@nimon.com', '$2b$12$sdCGUwqod4n45j8UAqVxSez5aZmKBEB8W35eN5iMtgWdnw.g0EIkW', 'BUYER', 'Najwa Saragih', 'Gang Moch. Toha No. 795, Bandar Lampung, PB 21005', 12278280);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer2@nimon.com', '$2b$12$KffyrIgUkY0vC.wk/PEzA.arJsiV2xkRofYLa1DhrAoEU6EQb.glO', 'BUYER', 'Keisha Pudjiastuti', 'Jl. R.E Martadinata No. 75, Palu, Nusa Tenggara Timur 40093', 9190580);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer3@nimon.com', '$2b$12$WnqRo7iz/HEC8Bf0RP6Zp.A.wjHNdHio7KLYPzoE51jXhRC0aoX0K', 'BUYER', 'Dalimin Hutasoit', 'Jalan Stasiun Wonokromo No. 51, Tanjungbalai, BE 31868', 2972990);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer4@nimon.com', '$2b$12$W5hQ9L7vGE5uas3YuT4BMeiL5IWRNthkitd4Iw7oI.HFRSjibnl76', 'BUYER', 'Ade Puspasari', 'Gg. Bangka Raya No. 113, Probolinggo, DI Yogyakarta 73819', 18529820);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer5@nimon.com', '$2b$12$ASWxzRgX9kiOGKCBKOBkEusTajEYN.8vyFqs9T.Yxprz/K.b4Vp.6', 'BUYER', 'R.M. Maryadi Pratama', 'Gang Ahmad Yani No. 196, Sabang, MA 94294', 8037270);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer6@nimon.com', '$2b$12$E.q5iV6hDyR/L2frm.APUeXWq9V1iWm4d.m45IlVxVSvZGl.thrjS', 'BUYER', 'Fathonah Nuraini', 'Jalan Jend. Sudirman No. 94, Pematangsiantar, BA 82358', 17250930);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer7@nimon.com', '$2b$12$KBSWzeSxxjDCef9jyYkGpe/U9OORaLd//bB9AH5s5K4edFH68kXZK', 'BUYER', 'Fitriani Zulaika, S.Kom', 'Gg. Suryakencana No. 145, Langsa, Maluku Utara 47646', 16949430);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer8@nimon.com', '$2b$12$zTrD8Jjk38xo7CIopSc4j.2pIZOA5zg7cJTEXbsLRFaDLnY2HGunC', 'BUYER', 'Shania Lailasari', 'Jl. Siliwangi No. 26, Kota Administrasi Jakarta Utara, Jawa Barat 89245', 8872650);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer9@nimon.com', '$2b$12$9LD1sFwPmgfyf6gTGeNCf.EKyDJBO9Tsb1kq51XDp8b/WVJLxbmdC', 'BUYER', 'Cinta Situmorang', 'Jl. Joyoboyo No. 594, Kota Administrasi Jakarta Utara, Kepulauan Bangka Belitung 63583', 13199420);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer10@nimon.com', '$2b$12$qUOOaYgnTqcZynRxyLkDVOWtYePOQ/1CoxgVSjzQ3e7ciXgrOGut2', 'BUYER', 'Viman Damanik', 'Jl. Bangka Raya No. 66, Batam, Jawa Timur 53677', 13963140);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer11@nimon.com', '$2b$12$T0.Eeq.PTF5mfAe3bvVZYuKhdzFqNKNCbGkK.hzpS.nL6aJj2raQG', 'BUYER', 'Edison Pranowo, S.E.I', 'Jalan Kutisari Selatan No. 322, Kota Administrasi Jakarta Barat, Kalimantan Utara 79024', 18928180);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer12@nimon.com', '$2b$12$CpkqO.JojVU2Hc4uEoh1rOMzhPFA5yAIBzWrfXPPVk6RcInf7vH86', 'BUYER', 'Mutia Nurdiyanti', 'Gg. Suniaraja No. 7, Kota Administrasi Jakarta Timur, Kalimantan Barat 20505', 4106130);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer13@nimon.com', '$2b$12$ZhVzuYpvpCLCS2qkHzEXEe3red9DqW31vean4E2gWoLLXR.hSQCDa', 'BUYER', 'R. Violet Pranowo', 'Jalan M.T Haryono No. 74, Malang, YO 65223', 1470960);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer14@nimon.com', '$2b$12$0GEYsI34WDjpoL/nWrotpulQamKViC4LUbbiSveMutGASgaMc1T5O', 'BUYER', 'Harsana Waskita', 'Gang Erlangga No. 1, Manado, Kalimantan Selatan 82660', 17902040);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer15@nimon.com', '$2b$12$ln9bL790pvX2NFYHVMZ6SeEswjouSY5n.ZryJ0UWIIchiA8UTt/yS', 'BUYER', 'Lala Pertiwi', 'Gang M.H Thamrin No. 95, Kupang, AC 45610', 7721420);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer16@nimon.com', '$2b$12$PSZ5ik7EN.8WQGhA9X43HeCYZv/OTkAPGipR9CymIiG7vywh8pcjS', 'BUYER', 'Surya Wastuti', 'Gang Dr. Djunjunan No. 22, Semarang, Jawa Tengah 10585', 5975970);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer17@nimon.com', '$2b$12$ECj1g0XCYluwFmUeWcsIm.M438oxeSDfJEuPE7JWx2e7iETy5xnTu', 'BUYER', 'T. Cengkal Hasanah', 'Jalan M.H Thamrin No. 684, Surabaya, JA 31210', 5313830);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer18@nimon.com', '$2b$12$6xWgjSYXgMFqaTdqrcML1eegwaESzaeIoZZTPaHMRT/xyuvm7h5Ei', 'BUYER', 'H. Tirta Latupono, S.Gz', 'Jl. W.R. Supratman No. 8, Palembang, Jawa Barat 98139', 10883610);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer19@nimon.com', '$2b$12$ORaw18OdGWWhUVJQl7lxqOIoISbJEvtGmpxTkGneaRb59dNhm9Q1.', 'BUYER', 'Bagiya Tamba', 'Gang Jend. A. Yani No. 9, Malang, Banten 79512', 15477390);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer20@nimon.com', '$2b$12$fNTeIMX5kz9k3I76z2jn4e.D1vkz/nWf9SruqTLQ0lV0cUCOmQPC.', 'BUYER', 'Hana Setiawan', 'Gang Sukajadi No. 205, Lhokseumawe, KS 86352', 5918800);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller21@nimon.com', '$2b$12$X7IjDZrDQe03YOT2x1CtO.nKZtypjgiGfjpatjrkuhbFdAXgE/BBW', 'SELLER', 'KH. Edison Iswahyudi', 'Jl. PHH. Mustofa No. 1, Sibolga, KI 37188', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller22@nimon.com', '$2b$12$QPXRllJFDk6f5Cu0bZI96ejpJeJZZOy/44ypLMSfm8jM0ik6Vkweu', 'SELLER', 'Mala Setiawan', 'Gang Stasiun Wonokromo No. 49, Kendari, SN 61426', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller23@nimon.com', '$2b$12$zgV4aECi2lDtLqdZqPEcde2B0Hhuvw/mf.Pvys6LhKMhvOZOs2L6S', 'SELLER', 'Yulia Nashiruddin, M.M.', 'Gg. Rajawali Timur No. 26, Tomohon, Riau 39470', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller24@nimon.com', '$2b$12$C1zg7C5L1HX7r3wCBwzqae8X94mL.7dFPMdZjI6BrLhX/SSHGaKJq', 'SELLER', 'Patricia Pradipta', 'Gang H.J Maemunah No. 7, Malang, SU 17535', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller25@nimon.com', '$2b$12$1fp8SV/8qdkKMTTNwfGOaujdrOvMlqXrsgKCTZvO8dkYPmxDj5k1u', 'SELLER', 'Ir. Paris Gunarto', 'Gang Ciwastra No. 283, Bitung, SR 42138', 0);

--- 3. TOKO (MILIK SELLER) ---
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (21, 'Perum Anggraini Tbk', '<b>Stand-alone neutral conglomeration</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (22, 'PD Wacana Rajasa', '<b>Self-enabling content-based protocol</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (23, 'PD Hutapea', '<b>Customer-focused contextually-based success</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (24, 'CV Sihotang', '<b>Visionary asynchronous conglomeration</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (25, 'UD Siregar Najmudin (Persero) Tbk', '<b>Profound web-enabled parallelism</b>', '/images/store/fake_logo.png', 0);

--- 4. PRODUK (MILIK TOKO) ---
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'Chicken Nugget Frozen Food 500gr Jingga 706', 'Delicious chicken nuggets. Frozen food, easy to cook. 500gr pack.', 451746, 69, '/public/uploads/ui/placeholder.png', ARRAY['makanan', 'beku', 'frozen food', 'ayam', 'nugget']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'Gayo Arabica Coffee Beans 100gr Merah bata 308', 'Freshly roasted 100% Gayo Arabica coffee beans. Medium roast. Notes of fruit and spice.', 368617, 190, '/public/uploads/ui/placeholder.png', ARRAY['makanan', 'minuman', 'kopi', 'sembako', 'arabica', 'gayo', 'coffee']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'Macbook Pro 14 Inch M3 Merah bata 816', 'Blazing-fast M3 Pro chip for creative professionals. Liquid Retina XDR display. Thin aluminum design. 18GB RAM.', 69808, 183, '/public/uploads/ui/placeholder.png', ARRAY['laptop', 'apple', 'macbook', 'elektronik', 'komputer', 'pro', 'm3']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'Women''s Oversized Hoodie Coklat tua 555', 'Cozy oversized fleece hoodie. Perfect for a relaxed and stylish look.', 76614, 79, '/public/uploads/ui/placeholder.png', ARRAY['pakaian', 'jaket', 'fashion', 'wanita', 'hoodie', 'oversized']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'Men''s Slim Fit Jeans Putih 314', 'Modern slim fit stretch denim jeans. Comfortable and stylish for daily use.', 237717, 182, '/public/uploads/ui/placeholder.png', ARRAY['pakaian', 'celana', 'jeans', 'fashion', 'pria', 'slim fit']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'Samsung 34" Ultrawide Monitor Nila 642', 'Curved ultrawide monitor for immersive gaming and productivity. 100Hz refresh rate. QLED technology.', 193901, 145, '/public/uploads/ui/placeholder.png', ARRAY['monitor', 'samsung', 'elektronik', 'komputer', 'ultrawide', 'gaming', 'curved']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'Chicken Nugget Frozen Food 500gr Coklat 840', 'Delicious chicken nuggets. Frozen food, easy to cook. 500gr pack.', 216452, 182, '/public/uploads/ui/placeholder.png', ARRAY['makanan', 'beku', 'frozen food', 'ayam', 'nugget']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'Gayo Arabica Coffee Beans 100gr Koral 130', 'Freshly roasted 100% Gayo Arabica coffee beans. Medium roast. Notes of fruit and spice.', 72313, 181, '/public/uploads/ui/placeholder.png', ARRAY['makanan', 'minuman', 'kopi', 'sembako', 'arabica', 'gayo', 'coffee']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'KYT Full Face Helmet Emas 990', 'Full face motorcycle helmet from KYT. SNI and DOT certified. Aerodynamic design.', 43605, 124, '/public/uploads/ui/placeholder.png', ARRAY['otomotif', 'helm', 'motor', 'aksesoris motor', 'kyt', 'helmet']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'ASUS Zenbook Duo (2024) Hijau muda 410', 'Dual-screen innovation for multitasking. Lightweight and powerful with Intel Core Ultra 9 processor and 32GB RAM. OLED screen.', 204859, 66, '/public/uploads/ui/placeholder.png', ARRAY['laptop', 'asus', 'elektronik', 'komputer', 'zenbook', 'dual screen', 'intel', 'oled']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'Original Potato Chips Snack Ungu tua 932', 'Classic salted original potato chips. Crispy, crunchy, and delicious snack.', 407831, 131, '/public/uploads/ui/placeholder.png', ARRAY['makanan', 'snack', 'ringan', 'potato', 'chips']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'HP Spectre x360 14 Nila 497', 'Premium 2-in-1 convertible laptop. Folds into a tablet. Luxury design, long battery life. Touchscreen included.', 35288, 60, '/public/uploads/ui/placeholder.png', ARRAY['laptop', 'hp', 'elektronik', 'komputer', '2-in-1', 'convertible', 'tablet', 'touchscreen']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'Samsung Galaxy S24 Ultra Hijau tua 137', 'Flagship smartphone with S Pen included. 200MP camera with incredible zoom. Galaxy AI features. Best Android phone.', 376730, 57, '/public/uploads/ui/placeholder.png', ARRAY['smartphone', 'samsung', 'gadget', 'elektronik', 'hp', 's pen', 'ai', 'android']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'Women''s Oversized Hoodie Kuning 716', 'Cozy oversized fleece hoodie. Perfect for a relaxed and stylish look.', 88845, 102, '/public/uploads/ui/placeholder.png', ARRAY['pakaian', 'jaket', 'fashion', 'wanita', 'hoodie', 'oversized']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'iPhone 15 Pro Jingga 864', 'Titanium body. A17 Pro chip. New Action Button. Pro camera system for photos and video. USB-C port.', 123203, 200, '/public/uploads/ui/placeholder.png', ARRAY['smartphone', 'apple', 'iphone', 'gadget', 'elektronik', 'hp', 'pro', 'titanium', 'ios']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'Logitech G Pro X Mechanical Keyboard Hitam 948', 'Professional-grade mechanical gaming keyboard. Swappable GX Blue Clicky switches. Tenkeyless (TKL) design.', 477217, 121, '/public/uploads/ui/placeholder.png', ARRAY['keyboard', 'logitech', 'aksesoris', 'komputer', 'gaming', 'mechanical']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'Logitech G Pro X Mechanical Keyboard Emas 650', 'Professional-grade mechanical gaming keyboard. Swappable GX Blue Clicky switches. Tenkeyless (TKL) design.', 112324, 97, '/public/uploads/ui/placeholder.png', ARRAY['keyboard', 'logitech', 'aksesoris', 'komputer', 'gaming', 'mechanical']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'KYT Full Face Helmet Perak 702', 'Full face motorcycle helmet from KYT. SNI and DOT certified. Aerodynamic design.', 329717, 44, '/public/uploads/ui/placeholder.png', ARRAY['otomotif', 'helm', 'motor', 'aksesoris motor', 'kyt', 'helmet']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'Men''s Cotton Combed T-Shirt Hijau tua 562', 'Soft and comfortable plain t-shirt. Made from 100% Cotton Combed 30s material.', 423308, 122, '/public/uploads/ui/placeholder.png', ARRAY['pakaian', 'kaos', 'fashion', 'pria', 'cotton', 'shirt']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'Men''s Cotton Combed T-Shirt Coklat 369', 'Soft and comfortable plain t-shirt. Made from 100% Cotton Combed 30s material.', 46026, 42, '/public/uploads/ui/placeholder.png', ARRAY['pakaian', 'kaos', 'fashion', 'pria', 'cotton', 'shirt']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, '"Bumi" Novel by Tere Liye Coklat 375', 'The first book in the "Bumi" series by best-selling author Tere Liye. Fantasy adventure.', 336631, 167, '/public/uploads/ui/placeholder.png', ARRAY['buku', 'hobi', 'novel', 'tere liye', 'book']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, 'iPhone 15 Pro Hijau 130', 'Titanium body. A17 Pro chip. New Action Button. Pro camera system for photos and video. USB-C port.', 42015, 41, '/public/uploads/ui/placeholder.png', ARRAY['smartphone', 'apple', 'iphone', 'gadget', 'elektronik', 'hp', 'pro', 'titanium', 'ios']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, 'Eiger Laptop Backpack Kuning 126', 'Durable backpack with dedicated 15-inch laptop sleeve. Water-resistant. Good for daily commute or hiking.', 187460, 112, '/public/uploads/ui/placeholder.png', ARRAY['tas', 'fashion', 'aksesoris', 'laptop', 'ransel', 'eiger', 'backpack']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, 'Men''s Cotton Combed T-Shirt Nila 968', 'Soft and comfortable plain t-shirt. Made from 100% Cotton Combed 30s material.', 403189, 20, '/public/uploads/ui/placeholder.png', ARRAY['pakaian', 'kaos', 'fashion', 'pria', 'cotton', 'shirt']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, 'Yamaha F310 Acoustic Guitar Hijau 947', 'Best-selling acoustic guitar for beginners. Great tone and quality. Includes a free gig bag.', 232720, 151, '/public/uploads/ui/placeholder.png', ARRAY['hobi', 'alat musik', 'gitar', 'yamaha', 'acoustic']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, 'Macbook Pro 14 Inch M3 Emas 534', 'Blazing-fast M3 Pro chip for creative professionals. Liquid Retina XDR display. Thin aluminum design. 18GB RAM.', 471166, 88, '/public/uploads/ui/placeholder.png', ARRAY['laptop', 'apple', 'macbook', 'elektronik', 'komputer', 'pro', 'm3']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, 'Green Tea Bags (25 bags) Biru laut 690', 'Premium green tea bags. Rich in antioxidants. A healthy and refreshing drink.', 72955, 156, '/public/uploads/ui/placeholder.png', ARRAY['makanan', 'minuman', 'teh', 'sehat', 'tea']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, 'Samsung Galaxy S24 Ultra Abu-abu 223', 'Flagship smartphone with S Pen included. 200MP camera with incredible zoom. Galaxy AI features. Best Android phone.', 336392, 59, '/public/uploads/ui/placeholder.png', ARRAY['smartphone', 'samsung', 'gadget', 'elektronik', 'hp', 's pen', 'ai', 'android']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, 'Chicken Nugget Frozen Food 500gr Biru 850', 'Delicious chicken nuggets. Frozen food, easy to cook. 500gr pack.', 173991, 54, '/public/uploads/ui/placeholder.png', ARRAY['makanan', 'beku', 'frozen food', 'ayam', 'nugget']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, 'Logitech MX Master 3S Mouse Hijau tua 667', 'Wireless performance mouse for productivity. MagSpeed scrolling. Quiet click. 8K DPI sensor.', 371809, 25, '/public/uploads/ui/placeholder.png', ARRAY['mouse', 'logitech', 'aksesoris', 'komputer', 'wireless', 'bluetooth']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'Men''s Slim Fit Jeans Emas 713', 'Modern slim fit stretch denim jeans. Comfortable and stylish for daily use.', 23618, 82, '/public/uploads/ui/placeholder.png', ARRAY['pakaian', 'celana', 'jeans', 'fashion', 'pria', 'slim fit']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'Catan Board Game Ungu 520', 'The classic strategy board game. Trade, build, and settle the island of Catan.', 68093, 72, '/public/uploads/ui/placeholder.png', ARRAY['mainan', 'hobi', 'board game', 'koleksi', 'catan']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'Indomie Mi Goreng (Carton) Jingga 192', 'A full carton of 40 packs of Indomie Mi Goreng instant noodles. The classic flavor.', 456593, 43, '/public/uploads/ui/placeholder.png', ARRAY['makanan', 'mie instan', 'sembako', 'indomie']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'Google Pixel 8 Pro Biru laut 236', 'The smartest smartphone camera. Best-in-class AI features from Google. Tensor G3 chip.', 215581, 105, '/public/uploads/ui/placeholder.png', ARRAY['smartphone', 'google', 'pixel', 'gadget', 'elektronik', 'hp', 'android', 'ai', 'camera']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'Chicken Nugget Frozen Food 500gr Coklat tua 275', 'Delicious chicken nuggets. Frozen food, easy to cook. 500gr pack.', 96678, 176, '/public/uploads/ui/placeholder.png', ARRAY['makanan', 'beku', 'frozen food', 'ayam', 'nugget']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'Women''s Oversized Hoodie Merah marun 429', 'Cozy oversized fleece hoodie. Perfect for a relaxed and stylish look.', 484753, 30, '/public/uploads/ui/placeholder.png', ARRAY['pakaian', 'jaket', 'fashion', 'wanita', 'hoodie', 'oversized']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'Men''s Flannel Long-Sleeve Shirt Perak 383', 'Classic plaid flannel shirt. Soft cotton material. Perfect for casual wear.', 337789, 22, '/public/uploads/ui/placeholder.png', ARRAY['pakaian', 'kemeja', 'fashion', 'pria', 'flannel', 'shirt']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'Eiger Laptop Backpack Abu-abu 462', 'Durable backpack with dedicated 15-inch laptop sleeve. Water-resistant. Good for daily commute or hiking.', 40494, 34, '/public/uploads/ui/placeholder.png', ARRAY['tas', 'fashion', 'aksesoris', 'laptop', 'ransel', 'eiger', 'backpack']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'Eiger Laptop Backpack Biru dongker 315', 'Durable backpack with dedicated 15-inch laptop sleeve. Water-resistant. Good for daily commute or hiking.', 312579, 58, '/public/uploads/ui/placeholder.png', ARRAY['tas', 'fashion', 'aksesoris', 'laptop', 'ransel', 'eiger', 'backpack']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'Legion 15 Gaming Laptop Merah 257', 'High-performance gaming laptop with Intel Core i7, Nvidia RTX 4060 VGA, and 16GB RAM. 165Hz screen.', 222219, 179, '/public/uploads/ui/placeholder.png', ARRAY['laptop', 'gaming', 'lenovo', 'elektronik', 'komputer', 'ram', 'vga', 'nvidia', 'intel']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, 'Corsa Tubeless Motorcycle Tire Nila 849', 'Corsa Platinum R99 tubeless tire for motorcycles. Excellent grip on wet and dry roads.', 400897, 195, '/public/uploads/ui/placeholder.png', ARRAY['otomotif', 'ban', 'motor', 'spare part', 'corsa', 'tire']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, 'Gayo Arabica Coffee Beans 100gr Ungu tua 775', 'Freshly roasted 100% Gayo Arabica coffee beans. Medium roast. Notes of fruit and spice.', 308266, 60, '/public/uploads/ui/placeholder.png', ARRAY['makanan', 'minuman', 'kopi', 'sembako', 'arabica', 'gayo', 'coffee']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, 'Corsa Tubeless Motorcycle Tire Nila 532', 'Corsa Platinum R99 tubeless tire for motorcycles. Excellent grip on wet and dry roads.', 112233, 148, '/public/uploads/ui/placeholder.png', ARRAY['otomotif', 'ban', 'motor', 'spare part', 'corsa', 'tire']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, '"Bumi" Novel by Tere Liye Jingga 800', 'The first book in the "Bumi" series by best-selling author Tere Liye. Fantasy adventure.', 61016, 114, '/public/uploads/ui/placeholder.png', ARRAY['buku', 'hobi', 'novel', 'tere liye', 'book']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, 'Logitech G Pro X Mechanical Keyboard Koral 356', 'Professional-grade mechanical gaming keyboard. Swappable GX Blue Clicky switches. Tenkeyless (TKL) design.', 476914, 58, '/public/uploads/ui/placeholder.png', ARRAY['keyboard', 'logitech', 'aksesoris', 'komputer', 'gaming', 'mechanical']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, 'Eiger Laptop Backpack Emas 750', 'Durable backpack with dedicated 15-inch laptop sleeve. Water-resistant. Good for daily commute or hiking.', 284763, 38, '/public/uploads/ui/placeholder.png', ARRAY['tas', 'fashion', 'aksesoris', 'laptop', 'ransel', 'eiger', 'backpack']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, '"Bumi" Novel by Tere Liye Hijau 319', 'The first book in the "Bumi" series by best-selling author Tere Liye. Fantasy adventure.', 86053, 147, '/public/uploads/ui/placeholder.png', ARRAY['buku', 'hobi', 'novel', 'tere liye', 'book']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, 'HP Spectre x360 14 Hijau muda 265', 'Premium 2-in-1 convertible laptop. Folds into a tablet. Luxury design, long battery life. Touchscreen included.', 80658, 98, '/public/uploads/ui/placeholder.png', ARRAY['laptop', 'hp', 'elektronik', 'komputer', '2-in-1', 'convertible', 'tablet', 'touchscreen']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, 'One Piece Action Figure - Luffy Ungu tua 681', 'High-quality collectible action figure of Monkey D. Luffy from One Piece. Gear 5 edition.', 60723, 106, '/public/uploads/ui/placeholder.png', ARRAY['mainan', 'hobi', 'koleksi', 'action figure', 'one piece', 'luffy', 'anime']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, 'Indomie Mi Goreng (Carton) Coklat tua 636', 'A full carton of 40 packs of Indomie Mi Goreng instant noodles. The classic flavor.', 181968, 104, '/public/uploads/ui/placeholder.png', ARRAY['makanan', 'mie instan', 'sembako', 'indomie']);

--- 5. KATEGORI PRODUK ---
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 1);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 1);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 2);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 2);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 3);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 4);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 4);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 5);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 5);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 6);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 6);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 7);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 8);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 8);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 9);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 10);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 11);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 11);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 12);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 13);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 14);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 14);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 15);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 16);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 17);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 17);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 18);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 18);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 19);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 19);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 20);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 20);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 21);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 21);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 22);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 22);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 23);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 24);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 24);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 25);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 25);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 26);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 27);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 28);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 28);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 29);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 29);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 30);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 31);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 31);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 32);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 32);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 33);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 34);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 34);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 35);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 36);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 37);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 38);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 38);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 39);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 39);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 40);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 41);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 41);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 42);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 42);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 43);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 44);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 44);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 45);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 45);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 46);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 46);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 47);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 47);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 48);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 48);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 49);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 50);

--- 6. ISI KERANJANG (CART) ---
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (4, 9, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (14, 48, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (1, 23, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (13, 36, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (20, 49, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (3, 20, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (6, 42, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (18, 17, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (13, 19, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (20, 12, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (16, 2, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (8, 49, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (1, 30, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (16, 21, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (7, 14, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (1, 17, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (7, 37, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (8, 39, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (19, 50, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (12, 17, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (20, 22, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (7, 27, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (3, 29, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (10, 22, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (16, 15, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (14, 15, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (15, 1, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (2, 46, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (17, 11, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (11, 28, 3);

--- 7. RIWAYAT PESANAN (ORDER) ---
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (13, 2, 0, 'Jalan M.T Haryono No. 74, Malang, YO 65223', 'waiting_approval', '2025-09-06 01:19:22');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (1, 17, 2, 112324, 224648);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (1, 15, 1, 123203, 123203);
UPDATE "Order" SET total_price = 347851 WHERE order_id = 1;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at) VALUES (6, 3, 0, 'Jalan Jend. Sudirman No. 94, Pematangsiantar, BA 82358', 'approved', '2025-11-01 18:52:48', '2025-11-01 18:58:13');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (2, 28, 1, 336392, 336392);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (2, 26, 1, 471166, 471166);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (2, 28, 2, 336392, 672784);
UPDATE "Order" SET total_price = 1480342 WHERE order_id = 2;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time, received_at) VALUES (11, 3, 0, 'Jalan Kutisari Selatan No. 322, Kota Administrasi Jakarta Barat, Kalimantan Utara 79024', 'received', '2025-09-30 23:03:51', '2025-10-25 10:53:40', '2025-10-27 01:29:24', '2025-10-28 08:41:17');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (3, 24, 1, 403189, 403189);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (3, 24, 2, 403189, 806378);
UPDATE "Order" SET total_price = 1209567 WHERE order_id = 3;
UPDATE Store SET balance = balance + 1209567 WHERE store_id = 3;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time, received_at) VALUES (19, 4, 0, 'Gang Jend. A. Yani No. 9, Malang, Banten 79512', 'received', '2025-01-16 03:59:47', '2025-10-21 05:03:53', '2025-10-24 22:57:06', '2025-11-01 03:09:02');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (4, 31, 3, 23618, 70854);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (4, 34, 3, 215581, 646743);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (4, 38, 3, 40494, 121482);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (4, 35, 1, 96678, 96678);
UPDATE "Order" SET total_price = 935757 WHERE order_id = 4;
UPDATE Store SET balance = balance + 935757 WHERE store_id = 4;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time) VALUES (2, 2, 0, 'Jl. R.E Martadinata No. 75, Palu, Nusa Tenggara Timur 40093', 'on_delivery', '2025-10-01 12:09:10', '2025-10-26 12:33:03', '2025-10-30 13:42:14');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (5, 11, 3, 407831, 1223493);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (5, 15, 3, 123203, 369609);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (5, 12, 1, 35288, 35288);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (5, 17, 2, 112324, 224648);
UPDATE "Order" SET total_price = 1853038 WHERE order_id = 5;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (4, 1, 0, 'Gg. Bangka Raya No. 113, Probolinggo, DI Yogyakarta 73819', 'waiting_approval', '2025-09-10 19:52:47');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (6, 7, 1, 216452, 216452);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (6, 1, 3, 451746, 1355238);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (6, 1, 2, 451746, 903492);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (6, 8, 2, 72313, 144626);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (6, 8, 2, 72313, 144626);
UPDATE "Order" SET total_price = 2764434 WHERE order_id = 6;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time) VALUES (3, 3, 0, 'Jalan Stasiun Wonokromo No. 51, Tanjungbalai, BE 31868', 'on_delivery', '2025-09-29 13:53:58', '2025-10-11 08:20:45', '2025-10-17 23:27:50');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (7, 25, 3, 232720, 698160);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (7, 25, 1, 232720, 232720);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (7, 29, 3, 173991, 521973);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (7, 24, 2, 403189, 806378);
UPDATE "Order" SET total_price = 2259231 WHERE order_id = 7;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (12, 4, 0, 'Gg. Suniaraja No. 7, Kota Administrasi Jakarta Timur, Kalimantan Barat 20505', 'waiting_approval', '2025-05-02 02:37:07');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (8, 33, 3, 456593, 1369779);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (8, 33, 3, 456593, 1369779);
UPDATE "Order" SET total_price = 2739558 WHERE order_id = 8;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at) VALUES (18, 1, 0, 'Jl. W.R. Supratman No. 8, Palembang, Jawa Barat 98139', 'approved', '2025-10-27 04:02:24', '2025-10-28 18:34:49');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (9, 3, 1, 69808, 69808);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (9, 4, 1, 76614, 76614);
UPDATE "Order" SET total_price = 146422 WHERE order_id = 9;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (13, 2, 0, 'Jalan M.T Haryono No. 74, Malang, YO 65223', 'waiting_approval', '2025-02-26 19:31:53');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (10, 14, 1, 88845, 88845);
UPDATE "Order" SET total_price = 88845 WHERE order_id = 10;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time) VALUES (7, 3, 0, 'Gg. Suryakencana No. 145, Langsa, Maluku Utara 47646', 'on_delivery', '2025-10-22 10:14:20', '2025-10-24 10:46:40', '2025-10-29 01:24:04');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (11, 30, 2, 371809, 743618);
UPDATE "Order" SET total_price = 743618 WHERE order_id = 11;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time, received_at) VALUES (16, 3, 0, 'Gang Dr. Djunjunan No. 22, Semarang, Jawa Tengah 10585', 'received', '2025-08-22 04:42:23', '2025-09-05 06:40:46', '2025-10-11 20:33:18', '2025-10-21 10:17:05');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (12, 27, 3, 72955, 218865);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (12, 23, 2, 187460, 374920);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (12, 22, 1, 42015, 42015);
UPDATE "Order" SET total_price = 635800 WHERE order_id = 12;
UPDATE Store SET balance = balance + 635800 WHERE store_id = 3;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time, received_at) VALUES (13, 1, 0, 'Jalan M.T Haryono No. 74, Malang, YO 65223', 'received', '2025-08-19 03:15:57', '2025-09-05 01:16:40', '2025-10-02 11:55:24', '2025-10-27 18:57:32');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (13, 10, 3, 204859, 614577);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (13, 7, 3, 216452, 649356);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (13, 3, 2, 69808, 139616);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (13, 9, 2, 43605, 87210);
UPDATE "Order" SET total_price = 1490759 WHERE order_id = 13;
UPDATE Store SET balance = balance + 1490759 WHERE store_id = 1;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time, received_at) VALUES (13, 1, 0, 'Jalan M.T Haryono No. 74, Malang, YO 65223', 'received', '2025-06-13 11:36:11', '2025-07-29 17:07:29', '2025-10-16 09:40:35', '2025-10-29 16:30:57');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (14, 3, 2, 69808, 139616);
UPDATE "Order" SET total_price = 139616 WHERE order_id = 14;
UPDATE Store SET balance = balance + 139616 WHERE store_id = 1;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (1, 2, 0, 'Gang Moch. Toha No. 795, Bandar Lampung, PB 21005', 'waiting_approval', '2025-03-06 22:27:01');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (15, 18, 3, 329717, 989151);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (15, 16, 3, 477217, 1431651);
UPDATE "Order" SET total_price = 2420802 WHERE order_id = 15;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time, received_at) VALUES (10, 5, 0, 'Jl. Bangka Raya No. 66, Batam, Jawa Timur 53677', 'received', '2025-03-01 20:26:42', '2025-05-08 14:44:00', '2025-10-02 03:14:45', '2025-10-04 06:41:26');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (16, 50, 1, 181968, 181968);
UPDATE "Order" SET total_price = 181968 WHERE order_id = 16;
UPDATE Store SET balance = balance + 181968 WHERE store_id = 5;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at) VALUES (16, 2, 0, 'Gang Dr. Djunjunan No. 22, Semarang, Jawa Tengah 10585', 'approved', '2025-05-27 19:32:46', '2025-06-05 10:20:33');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (17, 19, 2, 423308, 846616);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (17, 19, 3, 423308, 1269924);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (17, 19, 1, 423308, 423308);
UPDATE "Order" SET total_price = 2539848 WHERE order_id = 17;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time) VALUES (15, 3, 0, 'Gang M.H Thamrin No. 95, Kupang, AC 45610', 'on_delivery', '2025-07-04 00:21:37', '2025-09-16 13:14:08', '2025-09-27 04:11:56');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (18, 24, 2, 403189, 806378);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (18, 27, 3, 72955, 218865);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (18, 25, 2, 232720, 465440);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (18, 24, 1, 403189, 403189);
UPDATE "Order" SET total_price = 1893872 WHERE order_id = 18;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (10, 3, 0, 'Jl. Bangka Raya No. 66, Batam, Jawa Timur 53677', 'waiting_approval', '2025-01-03 11:32:58');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (19, 24, 2, 403189, 806378);
UPDATE "Order" SET total_price = 806378 WHERE order_id = 19;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at) VALUES (1, 5, 0, 'Gang Moch. Toha No. 795, Bandar Lampung, PB 21005', 'approved', '2025-09-07 20:28:57', '2025-10-15 04:02:14');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (20, 48, 2, 80658, 161316);
UPDATE "Order" SET total_price = 161316 WHERE order_id = 20;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (17, 4, 0, 'Jalan M.H Thamrin No. 684, Surabaya, JA 31210', 'waiting_approval', '2025-10-27 05:57:50');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (21, 33, 3, 456593, 1369779);
UPDATE "Order" SET total_price = 1369779 WHERE order_id = 21;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at) VALUES (11, 4, 0, 'Jalan Kutisari Selatan No. 322, Kota Administrasi Jakarta Barat, Kalimantan Utara 79024', 'approved', '2025-05-27 23:45:22', '2025-09-03 10:12:40');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (22, 36, 1, 484753, 484753);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (22, 32, 3, 68093, 204279);
UPDATE "Order" SET total_price = 689032 WHERE order_id = 22;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at) VALUES (10, 5, 0, 'Jl. Bangka Raya No. 66, Batam, Jawa Timur 53677', 'approved', '2025-03-26 09:46:08', '2025-10-24 04:13:21');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (23, 46, 1, 284763, 284763);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (23, 49, 2, 60723, 121446);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (23, 47, 3, 86053, 258159);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (23, 42, 3, 308266, 924798);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (23, 50, 3, 181968, 545904);
UPDATE "Order" SET total_price = 2135070 WHERE order_id = 23;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (5, 3, 0, 'Gang Ahmad Yani No. 196, Sabang, MA 94294', 'waiting_approval', '2025-10-19 05:30:12');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (24, 21, 1, 336631, 336631);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (24, 30, 1, 371809, 371809);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (24, 27, 1, 72955, 72955);
UPDATE "Order" SET total_price = 781395 WHERE order_id = 24;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, reject_reason) VALUES (4, 4, 0, 'Gg. Bangka Raya No. 113, Probolinggo, DI Yogyakarta 73819', 'rejected', '2025-06-21 10:29:51', '2025-07-19 02:51:14', 'Quasi impedit laboriosam tempore.');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (25, 32, 3, 68093, 204279);
UPDATE "Order" SET total_price = 204279 WHERE order_id = 25;

--- 8. MEMBUAT INDEKS FTS ---
CREATE INDEX IF NOT EXISTS idx_product_search ON Product USING GIN (search_vector);