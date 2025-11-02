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
        product_id SERIAL PRIMARY KEY, 
        store_id INT NOT NULL, 
        product_name VARCHAR(255) NOT NULL,
        description TEXT, 
        price INT NOT NULL CHECK (price >= 0), 
        stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
        main_image_path VARCHAR(255), 
        
        tags TEXT[] NULL, -- KOLOM TAG BARU (PostgreSQL Array)
        
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, 
        deleted_at TIMESTAMP NULL,
        
        search_vector tsvector,
        
        FOREIGN KEY (store_id) REFERENCES Store(store_id)
    );

    -- BUAT FUNCTION UNTUK UPDATE SEARCH VECTOR
    CREATE OR REPLACE FUNCTION update_product_search_vector()
    RETURNS TRIGGER AS $$
    BEGIN
        NEW.search_vector := to_tsvector('english', 
            COALESCE(NEW.product_name, '') || ' ' || 
            COALESCE(NEW.description, '') || ' ' || 
            COALESCE(array_to_string(NEW.tags, ' '), '')
        );
        RETURN NEW;
    END;
    $$ LANGUAGE plpgsql IMMUTABLE;

    -- BUAT TRIGGER UNTUK AUTO-UPDATE
    CREATE TRIGGER product_search_vector_update
    BEFORE INSERT OR UPDATE ON Product
    FOR EACH ROW
    EXECUTE FUNCTION update_product_search_vector();
        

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
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer1@nimon.com', 'hashed_password', 'BUYER', 'Cecep Andriani', 'Gg. Cempaka No. 0, Tegal, Riau 69837', 5149620);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer2@nimon.com', 'hashed_password', 'BUYER', 'Ganda Jailani', 'Gg. Antapani Lama No. 532, Padang Sidempuan, Sulawesi Selatan 95316', 7023210);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer3@nimon.com', 'hashed_password', 'BUYER', 'Paris Lazuardi', 'Gang Cikutra Timur No. 380, Tebingtinggi, PA 39406', 19965070);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer4@nimon.com', 'hashed_password', 'BUYER', 'Drs. Gandi Sihombing', 'Jalan Sentot Alibasa No. 85, Singkawang, YO 80182', 19618100);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer5@nimon.com', 'hashed_password', 'BUYER', 'Kairav Anggraini, M.M.', 'Jl. Moch. Ramdan No. 3, Bima, KI 48604', 650470);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer6@nimon.com', 'hashed_password', 'BUYER', 'T. Wira Adriansyah, S.Pt', 'Jalan Ir. H. Djuanda No. 550, Ambon, Maluku 33897', 12773890);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer7@nimon.com', 'hashed_password', 'BUYER', 'Ajiman Uwais', 'Jalan Medokan Ayu No. 904, Pangkalpinang, SB 85943', 16737370);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer8@nimon.com', 'hashed_password', 'BUYER', 'drg. Kasiyah Prasetyo, S.Gz', 'Jalan Ahmad Dahlan No. 038, Gorontalo, MA 39990', 3046290);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer9@nimon.com', 'hashed_password', 'BUYER', 'Yahya Najmudin', 'Jl. Moch. Ramdan No. 983, Pasuruan, JI 54314', 2652910);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer10@nimon.com', 'hashed_password', 'BUYER', 'Icha Wahyuni', 'Gang Kendalsari No. 525, Tual, PA 53786', 17359620);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer11@nimon.com', 'hashed_password', 'BUYER', 'Dinda Rajasa, S.H.', 'Gg. Suryakencana No. 8, Bontang, Sulawesi Tenggara 25223', 9237210);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer12@nimon.com', 'hashed_password', 'BUYER', 'Jaeman Usada', 'Jalan Ronggowarsito No. 50, Bandung, SS 89645', 958630);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer13@nimon.com', 'hashed_password', 'BUYER', 'Zelaya Sitompul', 'Gg. W.R. Supratman No. 6, Parepare, JI 82746', 3197730);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer14@nimon.com', 'hashed_password', 'BUYER', 'Najwa Wibisono, S.E.', 'Jl. Kebonjati No. 505, Bontang, Aceh 80136', 15587540);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer15@nimon.com', 'hashed_password', 'BUYER', 'Estiono Pranowo', 'Gg. Bangka Raya No. 05, Bima, NT 37719', 10068790);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer16@nimon.com', 'hashed_password', 'BUYER', 'Karen Nugroho, S.Pd', 'Jl. Pacuan Kuda No. 05, Palembang, BE 43440', 19242510);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer17@nimon.com', 'hashed_password', 'BUYER', 'R.A. Olivia Permadi, S.E.', 'Jalan HOS. Cokroaminoto No. 30, Samarinda, Nusa Tenggara Barat 48497', 7363170);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer18@nimon.com', 'hashed_password', 'BUYER', 'Arsipatra Widiastuti, M.Pd', 'Jalan Ciwastra No. 30, Medan, PB 07411', 2873590);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer19@nimon.com', 'hashed_password', 'BUYER', 'Adikara Simbolon', 'Jalan Laswi No. 27, Manado, JA 59381', 14334790);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer20@nimon.com', 'hashed_password', 'BUYER', 'Karma Prastuti', 'Jalan Sukajadi No. 434, Padang Sidempuan, Sumatera Selatan 52398', 10942570);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller21@nimon.com', 'hashed_password', 'SELLER', 'dr. Michelle Hakim, S.E.', 'Jalan Siliwangi No. 21, Metro, KR 48433', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller22@nimon.com', 'hashed_password', 'SELLER', 'Ghani Megantara', 'Jl. M.H Thamrin No. 21, Tual, Kepulauan Riau 10059', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller23@nimon.com', 'hashed_password', 'SELLER', 'Ellis Susanti, S.Sos', 'Gang Antapani Lama No. 757, Palembang, YO 91481', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller24@nimon.com', 'hashed_password', 'SELLER', 'R.M. Galuh Mahendra, S.Farm', 'Gg. Antapani Lama No. 149, Solok, BT 52401', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller25@nimon.com', 'hashed_password', 'SELLER', 'Rahmi Ardianto', 'Gang Cikutra Timur No. 80, Palu, YO 86941', 0);

--- 3. TOKO (MILIK SELLER) ---
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (21, 'PD Kusumo Wacana', '<b>De-engineered maximized Local Area Network</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (22, 'PT Saptono Tbk', '<b>Switchable transitional service-desk</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (23, 'CV Susanti Prasasta', '<b>Ergonomic methodical project</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (24, 'PD Rajata Zulkarnain', '<b>Re-contextualized bi-directional application</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (25, 'Perum Sirait', '<b>Synergistic demand-driven capability</b>', '/images/store/fake_logo.png', 0);

--- 4. PRODUK (MILIK TOKO) ---
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'Samsung 34" Ultrawide Monitor Kuning 484', 'Curved ultrawide monitor for immersive gaming and productivity. 100Hz refresh rate. QLED technology.', 282181, 39, '/public/uploads/ui/placeholder.png', ARRAY['monitor', 'samsung', 'elektronik', 'komputer', 'ultrawide', 'gaming', 'curved']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'Yamaha F310 Acoustic Guitar Merah 967', 'Best-selling acoustic guitar for beginners. Great tone and quality. Includes a free gig bag.', 293314, 162, '/public/uploads/ui/placeholder.png', ARRAY['hobi', 'alat musik', 'gitar', 'yamaha', 'acoustic']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'Indomie Mi Goreng (Carton) Biru laut 764', 'A full carton of 40 packs of Indomie Mi Goreng instant noodles. The classic flavor.', 82847, 188, '/public/uploads/ui/placeholder.png', ARRAY['makanan', 'mie instan', 'sembako', 'indomie']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'ASUS Zenbook Duo (2024) Ungu tua 531', 'Dual-screen innovation for multitasking. Lightweight and powerful with Intel Core Ultra 9 processor and 32GB RAM. OLED screen.', 429186, 151, '/public/uploads/ui/placeholder.png', ARRAY['laptop', 'asus', 'elektronik', 'komputer', 'zenbook', 'dual screen', 'intel', 'oled']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'Shell Helix Car Engine Oil 1L Magenta 840', 'Shell Helix HX7 1L synthetic car engine oil. Helps keep engines clean and running efficiently.', 329766, 51, '/public/uploads/ui/placeholder.png', ARRAY['otomotif', 'oli', 'mobil', 'spare part', 'shell', 'oil']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'Facial Serum with Niacinamide Zaitun 933', 'Brightening facial serum with 10% Niacinamide and Zinc. Helps reduce dark spots.', 24172, 51, '/public/uploads/ui/placeholder.png', ARRAY['kecantikan', 'skincare', 'kesehatan', 'wajah', 'serum', 'niacinamide']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'Legion 15 Gaming Laptop Emas 339', 'High-performance gaming laptop with Intel Core i7, Nvidia RTX 4060 VGA, and 16GB RAM. 165Hz screen.', 128917, 146, '/public/uploads/ui/placeholder.png', ARRAY['laptop', 'gaming', 'lenovo', 'elektronik', 'komputer', 'ram', 'vga', 'nvidia', 'intel']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'Original Potato Chips Snack Biru laut 144', 'Classic salted original potato chips. Crispy, crunchy, and delicious snack.', 289619, 99, '/public/uploads/ui/placeholder.png', ARRAY['makanan', 'snack', 'ringan', 'potato', 'chips']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'KYT Full Face Helmet Hijau 352', 'Full face motorcycle helmet from KYT. SNI and DOT certified. Aerodynamic design.', 237112, 4, '/public/uploads/ui/placeholder.png', ARRAY['otomotif', 'helm', 'motor', 'aksesoris motor', 'kyt', 'helmet']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (1, 'Men''s Cotton Combed T-Shirt Magenta 144', 'Soft and comfortable plain t-shirt. Made from 100% Cotton Combed 30s material.', 304399, 9, '/public/uploads/ui/placeholder.png', ARRAY['pakaian', 'kaos', 'fashion', 'pria', 'cotton', 'shirt']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'Chicken Nugget Frozen Food 500gr Nila 959', 'Delicious chicken nuggets. Frozen food, easy to cook. 500gr pack.', 239292, 135, '/public/uploads/ui/placeholder.png', ARRAY['makanan', 'beku', 'frozen food', 'ayam', 'nugget']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'Samsung 34" Ultrawide Monitor Ungu 537', 'Curved ultrawide monitor for immersive gaming and productivity. 100Hz refresh rate. QLED technology.', 306945, 96, '/public/uploads/ui/placeholder.png', ARRAY['monitor', 'samsung', 'elektronik', 'komputer', 'ultrawide', 'gaming', 'curved']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'HP Spectre x360 14 Merah marun 151', 'Premium 2-in-1 convertible laptop. Folds into a tablet. Luxury design, long battery life. Touchscreen included.', 22376, 47, '/public/uploads/ui/placeholder.png', ARRAY['laptop', 'hp', 'elektronik', 'komputer', '2-in-1', 'convertible', 'tablet', 'touchscreen']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'Men''s Mountain Sandals Merah marun 903', 'Durable outdoor sandals for hiking and adventures. Strong grip and comfortable straps.', 211742, 51, '/public/uploads/ui/placeholder.png', ARRAY['sandal', 'fashion', 'pria', 'outdoor', 'hiking']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'Green Tea Bags (25 bags) Perak 533', 'Premium green tea bags. Rich in antioxidants. A healthy and refreshing drink.', 116185, 97, '/public/uploads/ui/placeholder.png', ARRAY['makanan', 'minuman', 'teh', 'sehat', 'tea']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'Catan Board Game Abu-abu 732', 'The classic strategy board game. Trade, build, and settle the island of Catan.', 465630, 121, '/public/uploads/ui/placeholder.png', ARRAY['mainan', 'hobi', 'board game', 'koleksi', 'catan']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'Indomie Mi Goreng (Carton) Biru 124', 'A full carton of 40 packs of Indomie Mi Goreng instant noodles. The classic flavor.', 262765, 62, '/public/uploads/ui/placeholder.png', ARRAY['makanan', 'mie instan', 'sembako', 'indomie']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'Chicken Nugget Frozen Food 500gr Hijau tua 760', 'Delicious chicken nuggets. Frozen food, easy to cook. 500gr pack.', 342509, 90, '/public/uploads/ui/placeholder.png', ARRAY['makanan', 'beku', 'frozen food', 'ayam', 'nugget']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'Corsa Tubeless Motorcycle Tire Coklat 259', 'Corsa Platinum R99 tubeless tire for motorcycles. Excellent grip on wet and dry roads.', 71758, 48, '/public/uploads/ui/placeholder.png', ARRAY['otomotif', 'ban', 'motor', 'spare part', 'corsa', 'tire']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (2, 'Macbook Pro 14 Inch M3 Coklat tua 262', 'Blazing-fast M3 Pro chip for creative professionals. Liquid Retina XDR display. Thin aluminum design. 18GB RAM.', 388888, 56, '/public/uploads/ui/placeholder.png', ARRAY['laptop', 'apple', 'macbook', 'elektronik', 'komputer', 'pro', 'm3']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, 'Men''s Flannel Long-Sleeve Shirt Putih 295', 'Classic plaid flannel shirt. Soft cotton material. Perfect for casual wear.', 18660, 168, '/public/uploads/ui/placeholder.png', ARRAY['pakaian', 'kemeja', 'fashion', 'pria', 'flannel', 'shirt']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, 'Logitech MX Master 3S Mouse Jingga 317', 'Wireless performance mouse for productivity. MagSpeed scrolling. Quiet click. 8K DPI sensor.', 72725, 22, '/public/uploads/ui/placeholder.png', ARRAY['mouse', 'logitech', 'aksesoris', 'komputer', 'wireless', 'bluetooth']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, 'Catan Board Game Kuning 598', 'The classic strategy board game. Trade, build, and settle the island of Catan.', 133273, 46, '/public/uploads/ui/placeholder.png', ARRAY['mainan', 'hobi', 'board game', 'koleksi', 'catan']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, 'Dell XPS 13 Ultrabook Biru dongker 126', 'The ultimate Windows ultrabook. InfinityEdge bezel-less display, compact body. Intel Core i5 processor.', 122848, 116, '/public/uploads/ui/placeholder.png', ARRAY['laptop', 'dell', 'elektronik', 'komputer', 'ultrabook', 'intel']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, 'Men''s Slim Fit Jeans Magenta 306', 'Modern slim fit stretch denim jeans. Comfortable and stylish for daily use.', 481894, 166, '/public/uploads/ui/placeholder.png', ARRAY['pakaian', 'celana', 'jeans', 'fashion', 'pria', 'slim fit']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, 'Men''s Cotton Combed T-Shirt Coklat tua 315', 'Soft and comfortable plain t-shirt. Made from 100% Cotton Combed 30s material.', 452276, 111, '/public/uploads/ui/placeholder.png', ARRAY['pakaian', 'kaos', 'fashion', 'pria', 'cotton', 'shirt']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, 'Men''s Slim Fit Jeans Nila 997', 'Modern slim fit stretch denim jeans. Comfortable and stylish for daily use.', 445446, 137, '/public/uploads/ui/placeholder.png', ARRAY['pakaian', 'celana', 'jeans', 'fashion', 'pria', 'slim fit']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, 'Samsung Galaxy S24 Ultra Biru dongker 384', 'Flagship smartphone with S Pen included. 200MP camera with incredible zoom. Galaxy AI features. Best Android phone.', 349884, 192, '/public/uploads/ui/placeholder.png', ARRAY['smartphone', 'samsung', 'gadget', 'elektronik', 'hp', 's pen', 'ai', 'android']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, 'HP Spectre x360 14 Zaitun 983', 'Premium 2-in-1 convertible laptop. Folds into a tablet. Luxury design, long battery life. Touchscreen included.', 211425, 103, '/public/uploads/ui/placeholder.png', ARRAY['laptop', 'hp', 'elektronik', 'komputer', '2-in-1', 'convertible', 'tablet', 'touchscreen']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (3, 'Indomie Mi Goreng (Carton) Merah 192', 'A full carton of 40 packs of Indomie Mi Goreng instant noodles. The classic flavor.', 174052, 96, '/public/uploads/ui/placeholder.png', ARRAY['makanan', 'mie instan', 'sembako', 'indomie']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'Dell XPS 13 Ultrabook Biru muda 997', 'The ultimate Windows ultrabook. InfinityEdge bezel-less display, compact body. Intel Core i5 processor.', 339000, 31, '/public/uploads/ui/placeholder.png', ARRAY['laptop', 'dell', 'elektronik', 'komputer', 'ultrabook', 'intel']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'KYT Full Face Helmet Merah marun 338', 'Full face motorcycle helmet from KYT. SNI and DOT certified. Aerodynamic design.', 55980, 46, '/public/uploads/ui/placeholder.png', ARRAY['otomotif', 'helm', 'motor', 'aksesoris motor', 'kyt', 'helmet']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'Men''s Slim Fit Jeans Emas 142', 'Modern slim fit stretch denim jeans. Comfortable and stylish for daily use.', 265203, 13, '/public/uploads/ui/placeholder.png', ARRAY['pakaian', 'celana', 'jeans', 'fashion', 'pria', 'slim fit']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'ASUS Zenbook Duo (2024) Jingga 980', 'Dual-screen innovation for multitasking. Lightweight and powerful with Intel Core Ultra 9 processor and 32GB RAM. OLED screen.', 350169, 190, '/public/uploads/ui/placeholder.png', ARRAY['laptop', 'asus', 'elektronik', 'komputer', 'zenbook', 'dual screen', 'intel', 'oled']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'Women''s Oversized Hoodie Biru 609', 'Cozy oversized fleece hoodie. Perfect for a relaxed and stylish look.', 327728, 118, '/public/uploads/ui/placeholder.png', ARRAY['pakaian', 'jaket', 'fashion', 'wanita', 'hoodie', 'oversized']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'Legion 15 Gaming Laptop Coklat 218', 'High-performance gaming laptop with Intel Core i7, Nvidia RTX 4060 VGA, and 16GB RAM. 165Hz screen.', 163364, 163, '/public/uploads/ui/placeholder.png', ARRAY['laptop', 'gaming', 'lenovo', 'elektronik', 'komputer', 'ram', 'vga', 'nvidia', 'intel']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'Samsung Galaxy S24 Ultra Putih 258', 'Flagship smartphone with S Pen included. 200MP camera with incredible zoom. Galaxy AI features. Best Android phone.', 176660, 139, '/public/uploads/ui/placeholder.png', ARRAY['smartphone', 'samsung', 'gadget', 'elektronik', 'hp', 's pen', 'ai', 'android']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'Legion 15 Gaming Laptop Hijau 331', 'High-performance gaming laptop with Intel Core i7, Nvidia RTX 4060 VGA, and 16GB RAM. 165Hz screen.', 98089, 27, '/public/uploads/ui/placeholder.png', ARRAY['laptop', 'gaming', 'lenovo', 'elektronik', 'komputer', 'ram', 'vga', 'nvidia', 'intel']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'Casio G-Shock Watch Hijau muda 305', 'Classic G-Shock digital watch. Shock resistant and 200M water resistant.', 146503, 112, '/public/uploads/ui/placeholder.png', ARRAY['jam tangan', 'fashion', 'aksesoris', 'pria', 'casio', 'g-shock', 'watch']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (4, 'Casio G-Shock Watch Biru dongker 870', 'Classic G-Shock digital watch. Shock resistant and 200M water resistant.', 201222, 176, '/public/uploads/ui/placeholder.png', ARRAY['jam tangan', 'fashion', 'aksesoris', 'pria', 'casio', 'g-shock', 'watch']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, 'Macbook Pro 14 Inch M3 Biru dongker 734', 'Blazing-fast M3 Pro chip for creative professionals. Liquid Retina XDR display. Thin aluminum design. 18GB RAM.', 319371, 73, '/public/uploads/ui/placeholder.png', ARRAY['laptop', 'apple', 'macbook', 'elektronik', 'komputer', 'pro', 'm3']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, 'Macbook Pro 14 Inch M3 Hijau tua 477', 'Blazing-fast M3 Pro chip for creative professionals. Liquid Retina XDR display. Thin aluminum design. 18GB RAM.', 272330, 82, '/public/uploads/ui/placeholder.png', ARRAY['laptop', 'apple', 'macbook', 'elektronik', 'komputer', 'pro', 'm3']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, 'Catan Board Game Hijau tua 233', 'The classic strategy board game. Trade, build, and settle the island of Catan.', 208332, 186, '/public/uploads/ui/placeholder.png', ARRAY['mainan', 'hobi', 'board game', 'koleksi', 'catan']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, 'Samsung Galaxy S24 Ultra Emas 652', 'Flagship smartphone with S Pen included. 200MP camera with incredible zoom. Galaxy AI features. Best Android phone.', 496712, 152, '/public/uploads/ui/placeholder.png', ARRAY['smartphone', 'samsung', 'gadget', 'elektronik', 'hp', 's pen', 'ai', 'android']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, 'Samsung 34" Ultrawide Monitor Biru laut 405', 'Curved ultrawide monitor for immersive gaming and productivity. 100Hz refresh rate. QLED technology.', 262547, 116, '/public/uploads/ui/placeholder.png', ARRAY['monitor', 'samsung', 'elektronik', 'komputer', 'ultrawide', 'gaming', 'curved']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, 'KYT Full Face Helmet Hijau tua 644', 'Full face motorcycle helmet from KYT. SNI and DOT certified. Aerodynamic design.', 247115, 90, '/public/uploads/ui/placeholder.png', ARRAY['otomotif', 'helm', 'motor', 'aksesoris motor', 'kyt', 'helmet']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, 'Gayo Arabica Coffee Beans 100gr Hijau tua 574', 'Freshly roasted 100% Gayo Arabica coffee beans. Medium roast. Notes of fruit and spice.', 136227, 30, '/public/uploads/ui/placeholder.png', ARRAY['makanan', 'minuman', 'kopi', 'sembako', 'arabica', 'gayo', 'coffee']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, 'Men''s Cotton Combed T-Shirt Perak 636', 'Soft and comfortable plain t-shirt. Made from 100% Cotton Combed 30s material.', 22075, 68, '/public/uploads/ui/placeholder.png', ARRAY['pakaian', 'kaos', 'fashion', 'pria', 'cotton', 'shirt']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, 'Shell Helix Car Engine Oil 1L Ungu 851', 'Shell Helix HX7 1L synthetic car engine oil. Helps keep engines clean and running efficiently.', 382089, 27, '/public/uploads/ui/placeholder.png', ARRAY['otomotif', 'oli', 'mobil', 'spare part', 'shell', 'oil']);
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path, tags) VALUES (5, 'Samsung 34" Ultrawide Monitor Putih 509', 'Curved ultrawide monitor for immersive gaming and productivity. 100Hz refresh rate. QLED technology.', 428741, 107, '/public/uploads/ui/placeholder.png', ARRAY['monitor', 'samsung', 'elektronik', 'komputer', 'ultrawide', 'gaming', 'curved']);

--- 5. KATEGORI PRODUK ---
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 1);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 2);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 2);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 3);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 3);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 4);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 5);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 5);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 6);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 6);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 7);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 7);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 8);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 9);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 10);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 10);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 11);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 12);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 12);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 13);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 13);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 14);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 15);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 15);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 16);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 17);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 18);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 19);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 20);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 20);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 21);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 21);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 22);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 22);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 23);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 23);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 24);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 24);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 25);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 26);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 27);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 28);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 29);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 29);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 30);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 31);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 31);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 32);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 33);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 34);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 34);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 35);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 36);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 37);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 37);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 38);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 38);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 39);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 39);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 40);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 40);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 41);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 41);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 42);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 43);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 43);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 44);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 44);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 45);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 46);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 47);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 47);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 48);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 49);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 49);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 50);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 50);

--- 6. ISI KERANJANG (CART) ---
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (16, 47, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (13, 43, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (1, 41, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (1, 49, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (18, 4, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (20, 30, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (16, 45, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (1, 7, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (13, 25, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (16, 21, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (17, 30, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (20, 36, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (12, 1, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (7, 29, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (2, 21, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (20, 9, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (20, 25, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (8, 40, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (13, 22, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (6, 7, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (20, 44, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (20, 30, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (16, 8, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (16, 8, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (10, 23, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (2, 41, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (11, 40, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (19, 45, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (7, 35, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (17, 19, 2);

--- 7. RIWAYAT PESANAN (ORDER) ---
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time, received_at) VALUES (6, 5, 0, 'Jalan Ir. H. Djuanda No. 550, Ambon, Maluku 33897', 'received', '2025-07-07 10:52:28', '2025-07-26 18:10:14', '2025-10-30 12:03:59', '2025-11-01 03:00:43');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (1, 48, 2, 22075, 44150);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (1, 46, 3, 247115, 741345);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (1, 48, 2, 22075, 44150);
UPDATE "Order" SET total_price = 829645 WHERE order_id = 1;
UPDATE Store SET balance = balance + 829645 WHERE store_id = 5;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time, received_at) VALUES (10, 2, 0, 'Gang Kendalsari No. 525, Tual, PA 53786', 'received', '2025-07-17 19:19:13', '2025-09-08 17:00:56', '2025-10-31 13:06:23', '2025-11-01 06:13:24');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (2, 17, 3, 262765, 788295);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (2, 20, 2, 388888, 777776);
UPDATE "Order" SET total_price = 1566071 WHERE order_id = 2;
UPDATE Store SET balance = balance + 1566071 WHERE store_id = 2;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (12, 4, 0, 'Jalan Ronggowarsito No. 50, Bandung, SS 89645', 'waiting_approval', '2025-10-01 13:22:21');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (3, 37, 2, 176660, 353320);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (3, 36, 1, 163364, 163364);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (3, 37, 2, 176660, 353320);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (3, 35, 3, 327728, 983184);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (3, 34, 1, 350169, 350169);
UPDATE "Order" SET total_price = 2203357 WHERE order_id = 3;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time) VALUES (20, 3, 0, 'Jalan Sukajadi No. 434, Padang Sidempuan, Sumatera Selatan 52398', 'on_delivery', '2025-04-27 12:40:38', '2025-05-25 18:07:15', '2025-08-10 17:36:08');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (4, 23, 3, 133273, 399819);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (4, 21, 1, 18660, 18660);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (4, 25, 1, 481894, 481894);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (4, 28, 3, 349884, 1049652);
UPDATE "Order" SET total_price = 1950025 WHERE order_id = 4;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time) VALUES (15, 4, 0, 'Gg. Bangka Raya No. 05, Bima, NT 37719', 'on_delivery', '2025-03-29 16:11:56', '2025-05-13 16:21:31', '2025-06-02 23:08:43');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (5, 35, 2, 327728, 655456);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (5, 31, 3, 339000, 1017000);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (5, 37, 2, 176660, 353320);
UPDATE "Order" SET total_price = 2025776 WHERE order_id = 5;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (4, 2, 0, 'Jalan Sentot Alibasa No. 85, Singkawang, YO 80182', 'waiting_approval', '2025-05-06 11:20:18');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (6, 17, 1, 262765, 262765);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (6, 16, 3, 465630, 1396890);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (6, 17, 1, 262765, 262765);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (6, 13, 3, 22376, 67128);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (6, 13, 1, 22376, 22376);
UPDATE "Order" SET total_price = 2011924 WHERE order_id = 6;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, reject_reason) VALUES (1, 5, 0, 'Gg. Cempaka No. 0, Tegal, Riau 69837', 'rejected', '2025-08-02 12:58:48', '2025-10-24 22:38:33', 'Ratione dolores sint expedita quaerat nulla.');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (7, 43, 3, 208332, 624996);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (7, 41, 3, 319371, 958113);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (7, 49, 2, 382089, 764178);
UPDATE "Order" SET total_price = 2347287 WHERE order_id = 7;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time, received_at) VALUES (2, 4, 0, 'Gg. Antapani Lama No. 532, Padang Sidempuan, Sulawesi Selatan 95316', 'received', '2025-08-28 14:20:48', '2025-09-20 08:36:55', '2025-10-28 07:59:59', '2025-10-30 16:01:15');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (8, 39, 1, 146503, 146503);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (8, 39, 3, 146503, 439509);
UPDATE "Order" SET total_price = 586012 WHERE order_id = 8;
UPDATE Store SET balance = balance + 586012 WHERE store_id = 4;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, reject_reason) VALUES (18, 4, 0, 'Jalan Ciwastra No. 30, Medan, PB 07411', 'rejected', '2025-03-15 18:57:06', '2025-07-26 07:46:45', 'Quia ab et aliquam aliquam velit.');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (9, 37, 1, 176660, 176660);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (9, 35, 1, 327728, 327728);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (9, 38, 3, 98089, 294267);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (9, 40, 2, 201222, 402444);
UPDATE "Order" SET total_price = 1201099 WHERE order_id = 9;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time, received_at) VALUES (3, 2, 0, 'Gang Cikutra Timur No. 380, Tebingtinggi, PA 39406', 'received', '2025-07-06 04:10:38', '2025-09-12 21:59:56', '2025-09-28 15:50:52', '2025-10-23 06:42:00');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (10, 13, 3, 22376, 67128);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (10, 16, 1, 465630, 465630);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (10, 13, 2, 22376, 44752);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (10, 17, 2, 262765, 525530);
UPDATE "Order" SET total_price = 1103040 WHERE order_id = 10;
UPDATE Store SET balance = balance + 1103040 WHERE store_id = 2;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at) VALUES (5, 4, 0, 'Jl. Moch. Ramdan No. 3, Bima, KI 48604', 'approved', '2025-08-31 21:17:53', '2025-10-14 16:57:16');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (11, 40, 3, 201222, 603666);
UPDATE "Order" SET total_price = 603666 WHERE order_id = 11;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, reject_reason) VALUES (3, 1, 0, 'Gang Cikutra Timur No. 380, Tebingtinggi, PA 39406', 'rejected', '2025-10-23 10:22:42', '2025-10-24 13:13:24', 'Fugit voluptatum vel ad ea veritatis.');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (12, 9, 3, 237112, 711336);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (12, 3, 1, 82847, 82847);
UPDATE "Order" SET total_price = 794183 WHERE order_id = 12;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, reject_reason) VALUES (15, 4, 0, 'Gg. Bangka Raya No. 05, Bima, NT 37719', 'rejected', '2025-09-16 22:21:46', '2025-09-30 14:07:14', 'Exercitationem fugit numquam minima voluptatem.');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (13, 32, 2, 55980, 111960);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (13, 37, 2, 176660, 353320);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (13, 36, 2, 163364, 326728);
UPDATE "Order" SET total_price = 792008 WHERE order_id = 13;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (4, 2, 0, 'Jalan Sentot Alibasa No. 85, Singkawang, YO 80182', 'waiting_approval', '2025-02-23 12:09:27');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (14, 17, 1, 262765, 262765);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (14, 17, 2, 262765, 525530);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (14, 13, 2, 22376, 44752);
UPDATE "Order" SET total_price = 833047 WHERE order_id = 14;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time) VALUES (15, 2, 0, 'Gg. Bangka Raya No. 05, Bima, NT 37719', 'on_delivery', '2025-10-12 03:47:47', '2025-10-15 11:01:41', '2025-10-25 14:14:34');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (15, 11, 2, 239292, 478584);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (15, 15, 2, 116185, 232370);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (15, 12, 2, 306945, 613890);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (15, 19, 1, 71758, 71758);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (15, 15, 2, 116185, 232370);
UPDATE "Order" SET total_price = 1628972 WHERE order_id = 15;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time, received_at) VALUES (8, 5, 0, 'Jalan Ahmad Dahlan No. 038, Gorontalo, MA 39990', 'received', '2025-10-02 21:48:26', '2025-10-13 02:06:20', '2025-10-16 11:55:21', '2025-10-18 10:31:19');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (16, 47, 2, 136227, 272454);
UPDATE "Order" SET total_price = 272454 WHERE order_id = 16;
UPDATE Store SET balance = balance + 272454 WHERE store_id = 5;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (11, 5, 0, 'Gg. Suryakencana No. 8, Bontang, Sulawesi Tenggara 25223', 'waiting_approval', '2025-05-04 04:36:53');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (17, 50, 3, 428741, 1286223);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (17, 48, 3, 22075, 66225);
UPDATE "Order" SET total_price = 1352448 WHERE order_id = 17;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time) VALUES (16, 2, 0, 'Jl. Pacuan Kuda No. 05, Palembang, BE 43440', 'on_delivery', '2025-04-02 12:36:52', '2025-07-26 16:53:08', '2025-09-06 16:58:52');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (18, 11, 2, 239292, 478584);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (18, 15, 1, 116185, 116185);
UPDATE "Order" SET total_price = 594769 WHERE order_id = 18;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, reject_reason) VALUES (1, 1, 0, 'Gg. Cempaka No. 0, Tegal, Riau 69837', 'rejected', '2025-03-20 04:10:49', '2025-05-08 02:35:28', 'Pariatur iusto iure.');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (19, 4, 1, 429186, 429186);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (19, 4, 2, 429186, 858372);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (19, 8, 1, 289619, 289619);
UPDATE "Order" SET total_price = 1577177 WHERE order_id = 19;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time) VALUES (7, 4, 0, 'Jalan Medokan Ayu No. 904, Pangkalpinang, SB 85943', 'on_delivery', '2025-01-17 14:56:56', '2025-02-04 07:05:46', '2025-03-08 00:24:26');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (20, 37, 3, 176660, 529980);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (20, 33, 1, 265203, 265203);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (20, 40, 2, 201222, 402444);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (20, 33, 2, 265203, 530406);
UPDATE "Order" SET total_price = 1728033 WHERE order_id = 20;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time) VALUES (13, 4, 0, 'Gg. W.R. Supratman No. 6, Parepare, JI 82746', 'on_delivery', '2025-04-05 06:24:50', '2025-09-02 17:34:06', '2025-11-04 21:51:01');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (21, 36, 1, 163364, 163364);
UPDATE "Order" SET total_price = 163364 WHERE order_id = 21;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at) VALUES (18, 4, 0, 'Jalan Ciwastra No. 30, Medan, PB 07411', 'approved', '2025-09-13 14:57:38', '2025-09-16 01:08:44');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (22, 34, 1, 350169, 350169);
UPDATE "Order" SET total_price = 350169 WHERE order_id = 22;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at) VALUES (14, 1, 0, 'Jl. Kebonjati No. 505, Bontang, Aceh 80136', 'approved', '2025-05-25 06:30:49', '2025-10-11 09:28:14');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (23, 3, 1, 82847, 82847);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (23, 5, 2, 329766, 659532);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (23, 6, 3, 24172, 72516);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (23, 5, 3, 329766, 989298);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (23, 5, 3, 329766, 989298);
UPDATE "Order" SET total_price = 2793491 WHERE order_id = 23;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time, received_at) VALUES (18, 3, 0, 'Jalan Ciwastra No. 30, Medan, PB 07411', 'received', '2025-06-21 13:30:22', '2025-07-20 19:38:48', '2025-08-08 13:10:43', '2025-10-29 17:52:10');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (24, 28, 2, 349884, 699768);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (24, 25, 1, 481894, 481894);
UPDATE "Order" SET total_price = 1181662 WHERE order_id = 24;
UPDATE Store SET balance = balance + 1181662 WHERE store_id = 3;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (2, 4, 0, 'Gg. Antapani Lama No. 532, Padang Sidempuan, Sulawesi Selatan 95316', 'waiting_approval', '2025-07-24 00:00:17');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (25, 38, 1, 98089, 98089);
UPDATE "Order" SET total_price = 98089 WHERE order_id = 25;

--- 8. MEMBUAT INDEKS FTS ---
CREATE INDEX IF NOT EXISTS idx_product_search ON Product USING GIN (search_vector);