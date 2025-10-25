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
        main_image_path VARCHAR(255), created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, deleted_at TIMESTAMP NULL,
        FOREIGN KEY (store_id) REFERENCES Store(store_id)
    );
    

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
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer1@nimon.com', 'hashed_password', 'BUYER', 'Ibun Sinaga', 'Gg. Dipenogoro No. 5, Malang, MU 54591', 9927730);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer2@nimon.com', 'hashed_password', 'BUYER', 'Gara Anggraini', 'Jalan Tubagus Ismail No. 342, Kota Administrasi Jakarta Pusat, SN 75609', 3718145);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer3@nimon.com', 'hashed_password', 'BUYER', 'Maria Kuswoyo', 'Gg. Jend. A. Yani No. 5, Batu, Maluku Utara 75591', 6403185);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer4@nimon.com', 'hashed_password', 'BUYER', 'Cemani Pudjiastuti', 'Jl. Indragiri No. 0, Tanjungbalai, BE 33587', 5400585);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer5@nimon.com', 'hashed_password', 'BUYER', 'Lasmono Anggriawan', 'Jalan Kebonjati No. 022, Binjai, KS 44466', 1877265);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer6@nimon.com', 'hashed_password', 'BUYER', 'Damar Nurdiyanti', 'Gg. Sukabumi No. 9, Bandung, PB 87877', 8776215);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer7@nimon.com', 'hashed_password', 'BUYER', 'Mitra Santoso', 'Gang Kebonjati No. 277, Bogor, KT 28823', 6470325);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer8@nimon.com', 'hashed_password', 'BUYER', 'Gawati Hastuti, M.M.', 'Gg. Pelajar Pejuang No. 8, Pematangsiantar, BB 34365', 4959000);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer9@nimon.com', 'hashed_password', 'BUYER', 'H. Bagus Hastuti, S.T.', 'Gang Cihampelas No. 275, Tebingtinggi, KR 44602', 1040450);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer10@nimon.com', 'hashed_password', 'BUYER', 'H. Tedi Hidayat, M.Pd', 'Gang Peta No. 21, Tebingtinggi, Sulawesi Tengah 55581', 4878795);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer11@nimon.com', 'hashed_password', 'BUYER', 'Edi Haryanto', 'Jl. Yos Sudarso No. 4, Banda Aceh, Sulawesi Utara 65364', 9909970);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer12@nimon.com', 'hashed_password', 'BUYER', 'Qori Maulana', 'Jl. Ciwastra No. 16, Mojokerto, Bengkulu 28872', 7178910);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer13@nimon.com', 'hashed_password', 'BUYER', 'R. Edi Marpaung, S.T.', 'Gang Rajiman No. 800, Lubuklinggau, Sulawesi Utara 06923', 6682895);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer14@nimon.com', 'hashed_password', 'BUYER', 'Malik Wacana', 'Jalan Rajawali Barat No. 385, Bekasi, JI 71347', 8677335);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer15@nimon.com', 'hashed_password', 'BUYER', 'Dr. Vanesa Safitri', 'Gang Ciumbuleuit No. 2, Kendari, BE 40493', 3439470);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer16@nimon.com', 'hashed_password', 'BUYER', 'H. Jayadi Halim', 'Gang Cikutra Timur No. 6, Bau-Bau, KS 36921', 2960580);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer17@nimon.com', 'hashed_password', 'BUYER', 'Edi Wibowo', 'Jl. Suryakencana No. 844, Singkawang, YO 10170', 7559435);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer18@nimon.com', 'hashed_password', 'BUYER', 'Dimas Nashiruddin', 'Gang Kebonjati No. 1, Metro, KR 02533', 9713880);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer19@nimon.com', 'hashed_password', 'BUYER', 'Viman Widiastuti', 'Jalan Pasir Koja No. 5, Kediri, NT 82366', 7768985);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer20@nimon.com', 'hashed_password', 'BUYER', 'Drs. Ratih Hartati', 'Jalan Dr. Djunjunan No. 37, Banjarbaru, SN 74099', 5439620);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller21@nimon.com', 'hashed_password', 'SELLER', 'H. Agus Mustofa', 'Jalan Kapten Muslihat No. 79, Kotamobagu, BA 42532', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller22@nimon.com', 'hashed_password', 'SELLER', 'Dr. Hamzah Wahyuni, M.M.', 'Gg. Cikapayang No. 86, Binjai, Jawa Timur 60873', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller23@nimon.com', 'hashed_password', 'SELLER', 'Siti Suwarno', 'Jalan H.J Maemunah No. 2, Banjarmasin, Bengkulu 05693', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller24@nimon.com', 'hashed_password', 'SELLER', 'Zelda Kusumo', 'Jl. Dipenogoro No. 6, Ambon, RI 94449', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller25@nimon.com', 'hashed_password', 'SELLER', 'R.M. Gangsar Januar, M.Farm', 'Gg. PHH. Mustofa No. 1, Tegal, KS 26308', 0);

--- 3. TOKO (MILIK SELLER) ---
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (21, 'PD Puspita Natsir (Persero) Tbk', '<b>Optimized user-facing application</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (22, 'PT Putra', '<b>Multi-layered maximized open system</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (23, 'CV Pratama Hardiansyah Tbk', '<b>Decentralized 24hour policy</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (24, 'Perum Yulianti', '<b>Optional solution-oriented leverage</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (25, 'PT Santoso Anggraini Tbk', '<b>Integrated demand-driven time-frame</b>', '/images/store/fake_logo.png', 0);

--- 4. PRODUK (MILIK TOKO) ---
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Disintermediate E-Business Functionalities', 'Vitae illo quo quae. Minus voluptates sapiente molestias tempore dignissimos enim. Iure dolor quo officia quae.', 388937, 110, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Innovate Synergistic Mindshare', 'Nam modi voluptatum. Facilis in doloremque corporis magnam aspernatur consequatur. Totam quam rem doloribus officiis iste aut.', 322023, 62, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Revolutionize Dot-Com Methodologies', 'Veritatis cupiditate quisquam porro. Quae ad eos itaque porro est velit asperiores. Explicabo assumenda dolore inventore autem officia. Ea libero veniam excepturi dolor unde.', 341403, 104, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Benchmark Magnetic Schemas', 'Molestias mollitia quidem ab. Autem mollitia deleniti voluptates quod.
Similique aut rem consequatur blanditiis harum illum.', 157285, 149, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Iterate Real-Time E-Commerce', 'Magni sequi iure blanditiis error dolores asperiores. Perspiciatis consequatur iure expedita incidunt in delectus animi. Eaque enim sint maiores. Magnam temporibus eligendi provident iusto.', 374348, 53, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Enable 24/365 Technologies', 'Amet fugit labore accusamus molestiae saepe.
Esse delectus non ipsa. At culpa eius neque. Necessitatibus officiis ipsa saepe quibusdam exercitationem.', 345756, 111, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Re-Contextualize Innovative Action-Items', 'Inventore animi cumque maxime. At dolorem dolorum. Eos illo incidunt iure consectetur.
Accusamus accusantium minus explicabo ut. Excepturi voluptatibus illo doloremque quisquam repudiandae.', 342962, 121, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Integrate Seamless Methodologies', 'Distinctio velit molestias non natus suscipit officiis. Excepturi consectetur amet beatae. Perferendis ab natus ab provident id cum.
Animi quidem ipsa consectetur. Eos qui vitae voluptatibus.', 372589, 177, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Reinvent User-Centric Technologies', 'Quas impedit hic iste. Quas consectetur alias cum repellendus nobis adipisci.
Recusandae saepe aspernatur vero optio. Ea minima ut asperiores modi hic fugit. Iusto sunt et dolor ipsum possimus quis.', 370169, 108, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Grow Bricks-And-Clicks Channels', 'Repellat qui illum tenetur praesentium cupiditate voluptas. Quasi quas et dolorem magni. Atque minus occaecati saepe sed nostrum autem.', 248757, 94, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Generate Impactful Functionalities', 'Eaque provident fugit. Nihil sequi quam rerum. Ut saepe vel vitae. Odit veniam hic odio repellendus ab ab totam.
Voluptatem quae voluptates vitae iure. Minus cupiditate veritatis ipsa.', 385062, 153, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Target E-Business Partnerships', 'Voluptatem quisquam quaerat magni.
Fugiat maiores cumque hic nobis est dolore quis. Eum aliquam voluptate ipsa animi pariatur voluptatibus. Pariatur nisi nobis nam consequuntur.', 299402, 44, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Exploit One-To-One Convergence', 'Quasi quia ducimus voluptates. Blanditiis assumenda delectus quibusdam optio maxime exercitationem.', 154725, 71, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Revolutionize Seamless Initiatives', 'Laboriosam praesentium repellendus officia explicabo. Consectetur enim doloremque illo nam. Sequi sunt quia delectus tempore.', 123407, 158, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Enable Magnetic E-Markets', 'Ratione quaerat vitae repellendus. Iusto id labore quae. Occaecati aspernatur necessitatibus nesciunt aut expedita.
Placeat consequatur nostrum neque dolores explicabo. Quaerat odio illum quaerat.', 423457, 145, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Brand Collaborative Web Services', 'Debitis similique hic maiores omnis amet ullam. Praesentium harum officia facilis laudantium eaque aspernatur animi. Pariatur voluptatum odit quia cumque modi accusamus nisi.', 150232, 11, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Monetize Holistic Infrastructures', 'Accusamus nisi laudantium doloribus sed soluta ad. Quidem autem omnis expedita alias quasi. Asperiores fuga consequatur dolores. Doloribus molestias nisi quidem porro non veritatis.', 148512, 190, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Generate Collaborative Markets', 'Deserunt nemo porro nihil harum ad. Repudiandae iusto quam odit hic debitis.', 387538, 155, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Exploit Synergistic Functionalities', 'Incidunt quae recusandae quo tenetur incidunt animi. Quis enim non ipsum.', 107036, 29, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Incubate B2B Action-Items', 'Voluptatem deleniti dolore vel ut autem. Ea exercitationem odit occaecati expedita iste.', 176699, 49, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Brand Granular Relationships', 'Exercitationem minima voluptas commodi. Neque temporibus sint dolores veniam praesentium. Corrupti ab repellendus qui.
Aliquid dolorem itaque quisquam suscipit culpa odit.', 355512, 0, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Maximize Innovative Systems', 'Dolores eveniet iusto assumenda dicta. Repellat nemo molestiae veritatis quibusdam.', 286801, 122, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Drive User-Centric Methodologies', 'Nam est doloribus ducimus unde repellat. Expedita quod quae distinctio.', 109630, 103, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Enable Web-Enabled Action-Items', 'Error nihil quidem eos beatae. Dolores aperiam voluptatum ratione laborum placeat error. Velit suscipit eius impedit quis.
Consequatur esse aut ipsum ab. Esse exercitationem minima similique.', 412440, 150, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Architect Cross-Media Technologies', 'Sapiente nisi dolorem aperiam quod. Possimus quaerat ratione ratione exercitationem. Nisi id perferendis harum similique.', 22912, 137, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Architect B2C Bandwidth', 'Veniam qui itaque reprehenderit quisquam. Voluptatibus omnis quos cumque dignissimos quibusdam.', 238031, 104, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Monetize Viral Action-Items', 'Temporibus ullam ullam unde. Fugiat reiciendis natus praesentium. Quis unde temporibus earum atque suscipit.', 407186, 128, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Engage One-To-One Channels', 'Assumenda porro atque doloremque. Omnis iure et suscipit.
Aliquid amet voluptates dolore. At sunt voluptatum commodi.', 388004, 23, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Engage Global Users', 'Dolore itaque possimus nemo cumque nam tenetur. Rem sapiente ad dicta. Quis sed quidem ex necessitatibus quo odit.
Itaque explicabo voluptatem corporis porro.', 121245, 48, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Generate Customized Experiences', 'Blanditiis nostrum cupiditate illum a consequuntur. Debitis unde placeat numquam nisi nesciunt saepe. Quis sapiente dicta rem voluptatibus veniam.', 28204, 129, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Transition Sticky Interfaces', 'Dolorem nihil quo voluptate id modi labore. Ducimus vel dolorum veritatis ab. Sit fuga soluta ex ad ipsam.
Autem voluptate veritatis fuga numquam nemo. Fugit minus quos qui natus veniam quaerat.', 50458, 119, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Evolve Viral E-Tailers', 'Repellendus dolore ratione labore temporibus necessitatibus ut. Sapiente magni deleniti ex. Sunt asperiores odit. In laborum commodi temporibus dolorem adipisci ad.', 293736, 10, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Cultivate Viral Functionalities', 'Inventore error voluptate minima culpa.
Porro deleniti aspernatur quos repellat culpa labore.', 138066, 93, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Maximize User-Centric Technologies', 'Dignissimos eveniet odit recusandae illum fugit. Ipsa est tempore sit alias. Quisquam ipsum dolorem sunt ratione tempora.
Consequatur voluptatibus quibusdam perspiciatis dolorum.', 195225, 167, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Whiteboard Synergistic E-Services', 'Magni cumque praesentium earum ut fugit nobis. Nobis illum dignissimos pariatur odio. Vero doloribus iste hic eius dolores.', 185913, 47, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Expedite Intuitive Supply-Chains', 'Reiciendis tempore minima dolores voluptatem placeat error illo.
Eligendi sunt temporibus. Saepe nemo id sit quo libero minus.', 355520, 57, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Exploit Leading-Edge Channels', 'Vero harum dignissimos exercitationem dolore in aliquid. Temporibus at enim.', 284560, 161, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Redefine One-To-One Web-Readiness', 'Incidunt nobis officiis a in cumque perferendis. Id sapiente sapiente officiis perferendis. Iusto eum asperiores quasi.', 118499, 23, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Revolutionize Plug-And-Play E-Business', 'Sed pariatur architecto odit veniam culpa ab veniam.
Dolorum illo at recusandae sit. Minima ducimus iusto nam voluptate soluta nemo. Explicabo iste eius dolor beatae modi ipsum.', 78135, 154, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Innovate Dynamic Schemas', 'Sed itaque sit voluptatibus voluptatum beatae voluptates. Occaecati tempora tenetur.', 494450, 154, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Visualize Enterprise Schemas', 'Provident neque cum expedita ipsam. Delectus ipsa quam dolor.
Blanditiis accusantium facere dolorem quod esse. Sed voluptas nemo vitae. Dolorum dolores neque neque voluptate perspiciatis quisquam.', 198390, 99, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Reinvent Cross-Platform Web-Readiness', 'Eius modi sint quod voluptates cum suscipit. Nihil dolor perspiciatis eum.
Sed earum consequuntur dolorem optio labore. Temporibus laboriosam unde. Suscipit quidem optio quis et.', 472509, 31, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Enable Out-Of-The-Box Networks', 'Explicabo reiciendis aut. Ab libero ullam numquam cupiditate.
Doloremque iure nam iusto vel fugiat cum. Deserunt magni repellendus repudiandae voluptate facere expedita.', 111050, 88, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Target B2C Web Services', 'Ratione quos praesentium libero quidem quae. Nulla assumenda magni enim. Officiis ut veritatis dolorum.', 218194, 28, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Generate B2B Web-Readiness', 'Quam alias tenetur commodi sit omnis. Numquam beatae fugiat. Eligendi facilis sit.', 249190, 57, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Generate Leading-Edge E-Services', 'Voluptatum veritatis voluptates doloremque ullam voluptatibus.', 237624, 75, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Transition Distributed Methodologies', 'Veniam numquam non illo amet recusandae. Reprehenderit asperiores cum doloribus earum alias fugit. Odio accusantium enim nulla at tempora.', 238205, 73, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Drive Plug-And-Play Portals', 'Beatae modi asperiores repellendus.
Ad provident id at aliquid accusantium. Nobis minus rerum voluptatum quos exercitationem rerum veritatis.', 97293, 123, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Drive Back-End Bandwidth', 'Nobis similique in quos. Quas voluptatum magni necessitatibus harum perferendis consectetur.', 214938, 138, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Utilize Wireless Channels', 'Aspernatur atque impedit quas est eum cum commodi. Amet molestias ratione.
Doloribus quod recusandae quae quod ipsam. Similique neque sunt. Pariatur doloribus vitae.', 231294, 21, '/images/products/fake_product.png');

--- 5. KATEGORI PRODUK ---
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 1);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 1);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 2);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 3);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 4);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 4);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 5);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 5);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 6);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 7);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 8);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 8);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 9);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 9);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 10);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 11);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 12);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 13);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 13);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 14);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 15);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 15);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 16);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 16);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 17);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 17);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 18);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 18);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 19);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 20);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 20);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 21);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 22);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 23);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 23);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 24);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 25);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 26);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 26);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 27);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 28);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 28);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 29);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 29);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 30);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 30);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 31);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 31);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 32);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 32);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 33);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 33);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 34);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 34);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 35);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 36);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 37);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 38);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 39);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 39);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 40);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 40);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 41);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 41);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 42);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 43);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 43);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 44);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 44);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 45);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 46);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 47);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 47);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 48);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 48);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 49);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 50);

--- 6. ISI KERANJANG (CART) ---
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (6, 4, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (1, 19, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (3, 21, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (1, 13, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (8, 41, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (1, 19, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (12, 3, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (20, 26, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (5, 34, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (4, 45, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (16, 36, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (20, 46, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (8, 15, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (6, 31, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (20, 32, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (19, 38, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (5, 40, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (16, 36, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (20, 16, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (18, 14, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (19, 26, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (4, 12, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (12, 34, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (1, 11, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (7, 10, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (18, 20, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (15, 41, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (2, 38, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (2, 29, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (2, 42, 3);

--- 7. RIWAYAT PESANAN (ORDER) ---
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (16, 5, 0, 'Gang PHH. Mustofa No. 7, Subulussalam, JA 41140', 'on_delivery', '2025-09-18 15:00:42');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (1, 42, 1, 472509, 472509);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (1, 44, 1, 218194, 218194);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (1, 43, 3, 111050, 333150);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (1, 44, 1, 218194, 218194);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (1, 43, 2, 111050, 222100);
UPDATE "Order" SET total_price = 1464147 WHERE order_id = 1;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (12, 5, 0, 'Gang PHH. Mustofa No. 49, Palangkaraya, Sulawesi Utara 77455', 'on_delivery', '2025-07-17 09:51:38');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (2, 45, 1, 249190, 249190);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (2, 49, 3, 214938, 644814);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (2, 47, 3, 238205, 714615);
UPDATE "Order" SET total_price = 1608619 WHERE order_id = 2;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (15, 4, 0, 'Jalan Cihampelas No. 8, Bitung, JA 80835', 'received', '2025-08-09 05:49:25');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (3, 32, 3, 293736, 881208);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (3, 31, 1, 50458, 50458);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (3, 34, 2, 195225, 390450);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (3, 34, 1, 195225, 195225);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (3, 39, 3, 78135, 234405);
UPDATE "Order" SET total_price = 1751746 WHERE order_id = 3;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (17, 2, 0, 'Gang Astana Anyar No. 71, Singkawang, Lampung 64074', 'on_delivery', '2025-08-31 11:33:58');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (4, 16, 2, 150232, 300464);
UPDATE "Order" SET total_price = 300464 WHERE order_id = 4;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (20, 2, 0, 'Jalan Rajawali Barat No. 0, Metro, KB 37818', 'rejected', '2025-09-15 20:45:35');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (5, 14, 2, 123407, 246814);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (5, 16, 3, 150232, 450696);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (5, 17, 3, 148512, 445536);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (5, 14, 2, 123407, 246814);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (5, 16, 3, 150232, 450696);
UPDATE "Order" SET total_price = 1840556 WHERE order_id = 5;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (11, 2, 0, 'Jl. M.H Thamrin No. 174, Tangerang, Jambi 78884', 'on_delivery', '2025-09-30 03:13:10');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (6, 20, 2, 176699, 353398);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (6, 20, 1, 176699, 176699);
UPDATE "Order" SET total_price = 530097 WHERE order_id = 6;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (12, 1, 0, 'Gang Pasteur No. 190, Pekanbaru, Jawa Barat 25493', 'waiting_approval', '2025-02-27 19:57:09');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (7, 2, 1, 322023, 322023);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (7, 4, 1, 157285, 157285);
UPDATE "Order" SET total_price = 479308 WHERE order_id = 7;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (4, 3, 0, 'Jl. Pasteur No. 0, Pekanbaru, Sulawesi Utara 04045', 'rejected', '2025-02-03 20:34:07');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (8, 21, 1, 355512, 355512);
UPDATE "Order" SET total_price = 355512 WHERE order_id = 8;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (8, 3, 0, 'Jl. KH Amin Jasuta No. 4, Sabang, Jambi 94494', 'on_delivery', '2025-05-24 23:19:41');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (9, 22, 3, 286801, 860403);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (9, 25, 3, 22912, 68736);
UPDATE "Order" SET total_price = 929139 WHERE order_id = 9;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (4, 5, 0, 'Jalan Cihampelas No. 7, Tanjungpinang, Sumatera Utara 71206', 'waiting_approval', '2025-04-01 13:10:49');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (10, 42, 1, 472509, 472509);
UPDATE "Order" SET total_price = 472509 WHERE order_id = 10;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (8, 1, 0, 'Gang Suniaraja No. 717, Depok, LA 51238', 'on_delivery', '2025-05-03 10:13:00');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (11, 4, 2, 157285, 314570);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (11, 4, 1, 157285, 157285);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (11, 2, 1, 322023, 322023);
UPDATE "Order" SET total_price = 793878 WHERE order_id = 11;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (8, 4, 0, 'Gang Raya Setiabudhi No. 388, Yogyakarta, KU 05991', 'rejected', '2025-09-28 21:49:45');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (12, 32, 1, 293736, 293736);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (12, 31, 3, 50458, 151374);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (12, 39, 1, 78135, 78135);
UPDATE "Order" SET total_price = 523245 WHERE order_id = 12;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (6, 5, 0, 'Gang Ronggowarsito No. 51, Denpasar, Bengkulu 72461', 'rejected', '2025-05-24 06:16:50');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (13, 45, 1, 249190, 249190);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (13, 44, 3, 218194, 654582);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (13, 50, 2, 231294, 462588);
UPDATE "Order" SET total_price = 1366360 WHERE order_id = 13;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (11, 3, 0, 'Jl. Kiaracondong No. 318, Padangpanjang, Nusa Tenggara Barat 78062', 'approved', '2025-02-14 22:38:18');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (14, 30, 3, 28204, 84612);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (14, 24, 3, 412440, 1237320);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (14, 22, 1, 286801, 286801);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (14, 30, 1, 28204, 28204);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (14, 22, 3, 286801, 860403);
UPDATE "Order" SET total_price = 2497340 WHERE order_id = 14;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (10, 2, 0, 'Jl. Antapani Lama No. 082, Sorong, Sulawesi Tengah 70591', 'rejected', '2025-07-26 22:09:34');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (15, 12, 3, 299402, 898206);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (15, 14, 3, 123407, 370221);
UPDATE "Order" SET total_price = 1268427 WHERE order_id = 15;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (17, 4, 0, 'Jalan Pasteur No. 628, Banjarmasin, Kalimantan Selatan 33667', 'approved', '2025-05-01 18:50:35');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (16, 31, 1, 50458, 50458);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (16, 34, 1, 195225, 195225);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (16, 38, 2, 118499, 236998);
UPDATE "Order" SET total_price = 482681 WHERE order_id = 16;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (16, 3, 0, 'Gg. Jend. Sudirman No. 646, Cimahi, MU 40376', 'waiting_approval', '2025-08-08 00:17:36');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (17, 22, 1, 286801, 286801);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (17, 27, 3, 407186, 1221558);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (17, 22, 1, 286801, 286801);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (17, 27, 1, 407186, 407186);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (17, 23, 1, 109630, 109630);
UPDATE "Order" SET total_price = 2311976 WHERE order_id = 17;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (3, 3, 0, 'Jalan PHH. Mustofa No. 637, Gorontalo, KT 91910', 'received', '2025-03-05 01:49:01');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (18, 27, 2, 407186, 814372);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (18, 22, 1, 286801, 286801);
UPDATE "Order" SET total_price = 1101173 WHERE order_id = 18;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (17, 5, 0, 'Gang Cikutra Timur No. 538, Parepare, SU 46029', 'approved', '2025-08-04 18:09:22');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (19, 45, 1, 249190, 249190);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (19, 50, 2, 231294, 462588);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (19, 44, 1, 218194, 218194);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (19, 41, 1, 198390, 198390);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (19, 41, 1, 198390, 198390);
UPDATE "Order" SET total_price = 1326752 WHERE order_id = 19;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (16, 5, 0, 'Jalan Ahmad Yani No. 2, Salatiga, PB 17989', 'on_delivery', '2025-02-13 13:18:56');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (20, 46, 1, 237624, 237624);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (20, 42, 3, 472509, 1417527);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (20, 43, 1, 111050, 111050);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (20, 47, 2, 238205, 476410);
UPDATE "Order" SET total_price = 2242611 WHERE order_id = 20;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (14, 3, 0, 'Gg. M.H Thamrin No. 962, Blitar, NT 80710', 'approved', '2025-06-09 10:12:07');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (21, 25, 2, 22912, 45824);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (21, 28, 3, 388004, 1164012);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (21, 26, 2, 238031, 476062);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (21, 28, 3, 388004, 1164012);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (21, 29, 1, 121245, 121245);
UPDATE "Order" SET total_price = 2971155 WHERE order_id = 21;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (5, 1, 0, 'Jalan Kutai No. 650, Pasuruan, Kalimantan Tengah 14091', 'on_delivery', '2025-05-11 17:38:50');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (22, 2, 3, 322023, 966069);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (22, 3, 3, 341403, 1024209);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (22, 1, 2, 388937, 777874);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (22, 9, 1, 370169, 370169);
UPDATE "Order" SET total_price = 3138321 WHERE order_id = 22;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (15, 4, 0, 'Jalan Stasiun Wonokromo No. 528, Solok, Kalimantan Barat 47493', 'on_delivery', '2025-06-28 09:44:34');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (23, 38, 1, 118499, 118499);
UPDATE "Order" SET total_price = 118499 WHERE order_id = 23;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (19, 5, 0, 'Gang Peta No. 970, Samarinda, AC 76853', 'received', '2025-10-08 19:12:27');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (24, 50, 1, 231294, 231294);
UPDATE "Order" SET total_price = 231294 WHERE order_id = 24;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (8, 1, 0, 'Gg. Rawamangun No. 769, Tual, Banten 04000', 'approved', '2025-09-07 21:50:24');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (25, 10, 1, 248757, 248757);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (25, 1, 3, 388937, 1166811);
UPDATE "Order" SET total_price = 1415568 WHERE order_id = 25;