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
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer1@nimon.com', 'hashed_password', 'BUYER', 'drg. Almira Mulyani', 'Gg. Ir. H. Djuanda No. 4, Prabumulih, Nusa Tenggara Timur 71339', 18362790);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer2@nimon.com', 'hashed_password', 'BUYER', 'Olivia Wibowo', 'Gg. Waringin No. 3, Banda Aceh, KU 26084', 7700910);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer3@nimon.com', 'hashed_password', 'BUYER', 'R.M. Pranawa Sitorus, S.IP', 'Jalan Joyoboyo No. 2, Depok, KR 26969', 19297630);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer4@nimon.com', 'hashed_password', 'BUYER', 'Bakda Anggraini', 'Gg. Yos Sudarso No. 4, Cirebon, Kepulauan Riau 81068', 17410860);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer5@nimon.com', 'hashed_password', 'BUYER', 'Gamani Maheswara, S.E.I', 'Gang Tubagus Ismail No. 4, Sibolga, Lampung 56684', 13466850);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer6@nimon.com', 'hashed_password', 'BUYER', 'Sutan Gadang Purwanti', 'Jl. Abdul Muis No. 6, Tasikmalaya, JT 26487', 16779620);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer7@nimon.com', 'hashed_password', 'BUYER', 'dr. Lanang Pudjiastuti', 'Jalan Rajawali Timur No. 48, Langsa, Banten 58713', 18198080);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer8@nimon.com', 'hashed_password', 'BUYER', 'R.M. Dono Simanjuntak', 'Jalan Jakarta No. 85, Palopo, KB 36658', 17932530);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer9@nimon.com', 'hashed_password', 'BUYER', 'Gawati Nuraini', 'Jl. Indragiri No. 97, Bengkulu, DKI Jakarta 47886', 9511650);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer10@nimon.com', 'hashed_password', 'BUYER', 'Mahdi Latupono', 'Jl. Jamika No. 017, Depok, RI 86405', 8914730);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer11@nimon.com', 'hashed_password', 'BUYER', 'Dalimin Nainggolan, S.H.', 'Jl. Joyoboyo No. 93, Sungai Penuh, Maluku Utara 74380', 16370020);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer12@nimon.com', 'hashed_password', 'BUYER', 'Dadi Kusumo, S.E.', 'Jl. Jamika No. 245, Pekalongan, Kepulauan Bangka Belitung 58343', 12023060);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer13@nimon.com', 'hashed_password', 'BUYER', 'Karsana Astuti', 'Gg. Dipenogoro No. 6, Probolinggo, AC 59712', 10824200);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer14@nimon.com', 'hashed_password', 'BUYER', 'Laksana Mustofa, S.E.I', 'Jl. Pasteur No. 4, Sungai Penuh, ST 73415', 7686660);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer15@nimon.com', 'hashed_password', 'BUYER', 'Baktiono Anggraini', 'Jl. PHH. Mustofa No. 883, Mojokerto, Kalimantan Utara 19468', 3661100);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer16@nimon.com', 'hashed_password', 'BUYER', 'Vera Prayoga, M.Ak', 'Jalan Cikapayang No. 83, Tanjungbalai, Sumatera Selatan 60482', 20);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer17@nimon.com', 'hashed_password', 'BUYER', 'Gara Usamah', 'Gang Asia Afrika No. 10, Sungai Penuh, YO 53498', 11465060);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer18@nimon.com', 'hashed_password', 'BUYER', 'Kariman Suwarno', 'Jl. Soekarno Hatta No. 40, Bima, Jambi 57307', 7793840);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer19@nimon.com', 'hashed_password', 'BUYER', 'Ratih Mansur', 'Jl. Wonoayu No. 83, Tidore Kepulauan, ST 11898', 6812210);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer20@nimon.com', 'hashed_password', 'BUYER', 'Asirwada Farida', 'Gang Kutisari Selatan No. 672, Tangerang, JB 64698', 2357710);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller21@nimon.com', 'hashed_password', 'SELLER', 'Xanana Siregar, S.E.', 'Jl. H.J Maemunah No. 4, Kupang, Sulawesi Tengah 32337', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller22@nimon.com', 'hashed_password', 'SELLER', 'Yance Anggriawan, M.M.', 'Jalan Cikutra Barat No. 047, Kota Administrasi Jakarta Timur, Jawa Barat 85423', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller23@nimon.com', 'hashed_password', 'SELLER', 'Hartana Kurniawan, S.T.', 'Jl. Cikutra Timur No. 4, Sungai Penuh, BT 59894', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller24@nimon.com', 'hashed_password', 'SELLER', 'Drs. Ibrahim Widiastuti', 'Jalan Sukajadi No. 18, Cilegon, BB 55051', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller25@nimon.com', 'hashed_password', 'SELLER', 'Cakrajiya Prasetya', 'Jalan Tubagus Ismail No. 9, Palembang, BT 26824', 0);

--- 3. TOKO (MILIK SELLER) ---
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (21, 'Perum Andriani Tbk', '<b>Open-architected demand-driven benchmark</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (22, 'PT Hakim', '<b>Grass-roots demand-driven array</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (23, 'UD Saefullah Maryati', '<b>Open-source tertiary hardware</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (24, 'PD Prayoga Riyanti', '<b>Visionary context-sensitive Local Area Network</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (25, 'CV Uyainah Rajata', '<b>Stand-alone reciprocal data-warehouse</b>', '/images/store/fake_logo.png', 0);

--- 4. PRODUK (MILIK TOKO) ---
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Innovate Front-End Channels', 'Quae eveniet exercitationem. Recusandae autem ea voluptatem esse odit. Repellendus eius aspernatur deserunt.', 390553, 192, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Monetize Visionary E-Commerce', 'Illum aperiam maiores accusamus beatae.
Ducimus occaecati illo optio. Ad nostrum quia ut ipsum. Pariatur aperiam vitae labore nobis.
Quas voluptatum voluptatum odio. Error fugit deleniti totam.', 318756, 179, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Enable Leading-Edge Eyeballs', 'Ullam saepe placeat quod labore praesentium vero. Impedit sequi labore culpa animi vel repudiandae. Iste impedit facilis sunt numquam qui harum perspiciatis.', 359164, 160, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Productize Frictionless Metrics', 'Sequi atque maiores veritatis eveniet. Sunt illum repellat aliquid aliquid laboriosam. Non dolorem ipsum voluptas. Cumque sint dicta officia non velit.
Blanditiis pariatur dolor eius in cumque sed.', 70770, 190, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Cultivate Efficient Methodologies', 'Corporis provident illum natus. Consequatur praesentium enim sit soluta laborum. Quae maxime fuga.', 423402, 89, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Revolutionize Cross-Platform Markets', 'Eaque facilis quae dolorem officia reprehenderit non. Cupiditate nobis rem dolorem et quisquam eos.', 86347, 137, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Innovate Back-End Technologies', 'Eaque aliquid cupiditate hic. Quae id dolore et dolorum dolor nesciunt.
Nisi laudantium quod totam. Nihil nostrum nobis nostrum necessitatibus error.', 100836, 71, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Facilitate B2B Bandwidth', 'Qui voluptatem est quo vitae ab. Eum quaerat quisquam vero velit laudantium dolore.
Voluptatum officia quam in. Provident fugiat minus aspernatur totam.', 184705, 31, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Morph Customized E-Commerce', 'Enim voluptatum nostrum non. Reiciendis molestias voluptas exercitationem ullam odio rem. Iusto adipisci fuga sunt.', 36101, 200, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'E-Enable Dynamic Synergies', 'Vero repudiandae voluptatum nulla assumenda tempora. Veniam natus nam dolorem.
Itaque eligendi rem cumque ex nemo neque. Dolore laborum asperiores ipsam vero eos. Harum corporis numquam.', 385921, 19, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Strategize Collaborative Technologies', 'Dicta quam expedita sit placeat ut est. Eaque provident voluptas corrupti quibusdam quia.', 276820, 141, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Engineer User-Centric Architectures', 'Maiores accusantium quidem. Occaecati quisquam neque necessitatibus dignissimos veniam aperiam.', 407242, 96, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Iterate Dynamic Content', 'Qui blanditiis eligendi ducimus quia quisquam. Doloribus maiores vero error similique. Blanditiis nemo laborum.
Rerum ratione voluptates impedit. Doloremque eos nam dolore.', 153605, 3, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Enhance Cutting-Edge Platforms', 'Vero porro sunt vitae dolorem corrupti saepe. Ipsum aliquam ea cumque iure in quasi voluptatem.', 288118, 4, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Extend Visionary Mindshare', 'A quidem molestiae. Animi assumenda magni voluptate nisi alias.
Totam amet sed corporis sint asperiores voluptatem nulla. Similique maiores asperiores pariatur. Dolorum aliquid reprehenderit amet.', 326243, 102, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Evolve Bleeding-Edge E-Services', 'Beatae sed porro quasi beatae quisquam quibusdam. Perspiciatis voluptatibus magnam quaerat vero at vitae. Pariatur quas totam.
Eaque rerum minus repellat.
Sunt inventore tempora iusto in ratione ut.', 47712, 190, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Scale Granular Mindshare', 'Nobis ullam modi id. Dolorum molestias maxime laborum reiciendis excepturi at. Eligendi iste neque magni alias.
Blanditiis iusto labore quod eos. Natus repellat enim.', 91326, 22, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Morph Proactive Experiences', 'Voluptas ipsa fugit laborum. Incidunt quia illo necessitatibus.
Doloribus porro ipsam rem. Ullam magni laboriosam aut odio.', 303374, 67, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Syndicate Collaborative Action-Items', 'Aut illo nihil distinctio laborum. Incidunt praesentium nihil necessitatibus.
Reprehenderit voluptas quasi sed.', 406587, 132, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Facilitate Frictionless Initiatives', 'Modi doloribus vitae non aliquid. Perspiciatis voluptates nesciunt dolore similique in. Ad veniam velit ab.', 441633, 169, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Repurpose E-Business Systems', 'Eos esse eum quaerat cupiditate dolore. Hic quaerat corporis inventore.', 46726, 87, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Engage Next-Generation Content', 'Facilis quo ullam tenetur vel. Provident nostrum maxime eligendi accusamus enim placeat ab. Cum ad nemo ea.', 138068, 84, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Utilize Leading-Edge Info-Mediaries', 'Voluptates ad corporis excepturi corporis voluptas fuga. Ullam culpa totam quos voluptate porro.
Laudantium quisquam sint commodi aperiam. Sint maiores quos voluptas praesentium quos.', 478113, 13, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Syndicate Intuitive Platforms', 'Optio quas corporis praesentium. Velit maxime est magnam et amet.', 258195, 197, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Re-Intermediate Intuitive Functionalities', 'Amet autem labore ad est facilis. Occaecati illum odio velit provident placeat. Alias omnis magnam exercitationem iusto aliquam placeat.', 247316, 114, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Embrace Strategic Roi', 'Magni sunt aspernatur quam. Eaque velit temporibus culpa amet. In libero aliquid.
In voluptate voluptates totam. Consequuntur officia alias ut.', 324905, 92, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Empower Scalable Portals', 'Rem quis assumenda nam ducimus voluptatum molestiae. Perspiciatis odio fugit sed. Ut commodi ullam voluptatum necessitatibus.', 464124, 76, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Aggregate Web-Enabled Initiatives', 'Dolores quisquam nemo quidem veritatis. Blanditiis tempora commodi quaerat ut. Blanditiis rem autem a commodi. Aspernatur facere eligendi et.', 367208, 6, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Generate Frictionless Channels', 'Reiciendis nulla facere eius eaque pariatur.
Reiciendis modi ratione laboriosam quae minus mollitia quam. Dolor tenetur recusandae sunt nisi dolor.', 261432, 111, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Matrix Transparent Metrics', 'Velit cumque delectus fugiat eaque mollitia. Ut vero delectus voluptatibus.
Similique nostrum eius fugiat itaque. Illum excepturi dolorum et. Praesentium mollitia at inventore amet harum tenetur.', 209326, 193, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Reinvent Vertical Networks', 'Dolorum recusandae voluptatibus facere nobis totam nemo. Tempore eius ratione. Minus praesentium ad deserunt recusandae consequuntur esse.', 339549, 70, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Embrace Compelling Supply-Chains', 'Aperiam voluptatum nulla eveniet ipsum. Autem expedita dolorum autem. Voluptatibus libero dicta porro fuga.', 16655, 128, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Productize Killer Portals', 'Excepturi quibusdam veniam. Expedita impedit dolores. Unde cupiditate eaque nihil.
Officia officiis dolores quam. Dolor quae laudantium autem minus distinctio esse. Facere ipsum culpa dolor quidem.', 337718, 102, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Grow Customized Mindshare', 'Reiciendis sint voluptatum temporibus nesciunt. Aperiam adipisci ratione natus possimus.', 463175, 91, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Deliver Robust Eyeballs', 'Fugiat inventore provident.
Eos eum voluptatibus reprehenderit.
Quo perferendis dignissimos delectus perspiciatis quibusdam. Laboriosam voluptatum nam repellat. Et eos omnis.
Qui deserunt eaque.', 272724, 75, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Seize Intuitive Platforms', 'Vero asperiores autem dicta. Laborum molestias eius officia. Corporis nisi sed corrupti.
Officia asperiores atque molestiae sed adipisci. Et voluptatibus sapiente.', 496304, 171, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Re-Intermediate Dynamic Metrics', 'Consequuntur eius ullam quo tempore consectetur autem. Optio voluptatibus asperiores dolorem.', 365904, 130, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Enhance Intuitive Roi', 'Quisquam soluta quidem est.
Molestias a ducimus laudantium odit animi.
Aspernatur doloribus delectus nesciunt natus voluptate numquam. Labore ducimus ad cumque. Neque animi et ipsa deserunt eligendi.', 198853, 155, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Strategize Killer Convergence', 'Assumenda numquam magni voluptatibus alias. Est itaque quasi vitae aliquam alias reprehenderit. Non eveniet ipsum quod.', 467648, 89, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Enable Ubiquitous Initiatives', 'Non dolor nihil rem saepe temporibus iure. Aut incidunt voluptatem corrupti veniam cumque. Voluptate pariatur consequatur consectetur.
Vel aspernatur voluptatem a voluptates veritatis.', 299667, 150, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Aggregate Efficient Paradigms', 'Quia ducimus modi. Culpa modi aperiam.
Est tempora iste quaerat. Architecto porro maiores doloribus deleniti distinctio sunt. Praesentium accusamus commodi error.', 230428, 1, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Transform Out-Of-The-Box Communities', 'Modi excepturi distinctio at quod fugiat ipsam. Asperiores officia earum accusantium recusandae.', 241023, 56, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Incentivize One-To-One Communities', 'Ducimus impedit quas eos tenetur fugit tempore. Aliquam inventore repellendus consequatur veniam dolorem.
Est expedita ipsa enim voluptatem cumque. Nobis voluptatum cum porro consequatur voluptate.', 80580, 195, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Evolve One-To-One Synergies', 'Quis fuga aliquam veniam eveniet earum. Voluptatibus ea quasi incidunt.
Ut placeat quidem atque. Commodi nisi beatae velit iusto.', 106690, 139, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Streamline Killer Portals', 'Similique enim delectus et suscipit iusto mollitia aliquid. Minus eius corrupti atque reiciendis non. Ducimus quod omnis deleniti laborum temporibus.', 388263, 92, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Reinvent Mission-Critical E-Business', 'Saepe eius cupiditate reprehenderit. Quia fuga cum sint debitis.', 337398, 192, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Scale Best-Of-Breed Methodologies', 'Quae magni pariatur consequuntur. Dignissimos facilis sapiente facere magnam ducimus magnam. Earum cum inventore corporis magni ullam placeat eaque. Quas ipsum quod ipsum magnam minus aliquam porro.', 52716, 177, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Productize 24/7 Convergence', 'Officia adipisci pariatur iusto. Doloremque sunt perspiciatis possimus. Occaecati sunt nostrum cum doloribus.', 242057, 155, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Innovate User-Centric Info-Mediaries', 'Qui dicta corrupti architecto fuga autem. Voluptatem delectus sint nisi.
Quod necessitatibus quisquam iusto eligendi. Rerum iste pariatur.', 1698, 7, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Target Global E-Business', 'Voluptatum architecto maxime possimus maiores. Laboriosam labore vitae.
Similique quae repellat animi at rerum quod.
Quae laudantium praesentium repudiandae sapiente.', 264164, 55, '/images/products/fake_product.png');

--- 5. KATEGORI PRODUK ---
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 1);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 1);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 2);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 3);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 4);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 4);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 5);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 6);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 7);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 7);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 8);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 9);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 9);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 10);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 11);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 12);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 13);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 13);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 14);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 15);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 15);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 16);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 16);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 17);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 17);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 18);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 18);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 19);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 19);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 20);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 20);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 21);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 21);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 22);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 23);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 23);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 24);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 24);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 25);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 25);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 26);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 26);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 27);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 28);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 29);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 29);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 30);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 31);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 32);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 32);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 33);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 33);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 34);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 35);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 35);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 36);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 36);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 37);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 37);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 38);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 38);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 39);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 40);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 40);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 41);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 41);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 42);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 42);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 43);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 43);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 44);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 45);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 45);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 46);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 46);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 47);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 48);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 49);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 49);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 50);

--- 6. ISI KERANJANG (CART) ---
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (2, 30, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (5, 11, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (14, 49, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (14, 37, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (17, 29, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (15, 45, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (3, 45, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (19, 21, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (13, 15, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (9, 44, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (19, 24, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (16, 8, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (12, 39, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (11, 27, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (15, 39, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (10, 26, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (12, 19, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (6, 29, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (13, 26, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (19, 49, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (5, 50, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (15, 2, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (1, 1, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (20, 24, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (8, 35, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (19, 48, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (10, 46, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (8, 37, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (15, 16, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (18, 23, 3);

--- 7. RIWAYAT PESANAN (ORDER) ---
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time, received_at) VALUES (11, 1, 0, 'Jl. Joyoboyo No. 93, Sungai Penuh, Maluku Utara 74380', 'received', '2025-07-28 11:40:52', '2025-08-01 17:02:49', '2025-09-23 02:41:00', '2025-09-23 11:43:37');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (1, 1, 3, 390553, 1171659);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (1, 2, 1, 318756, 318756);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (1, 1, 1, 390553, 390553);
UPDATE "Order" SET total_price = 1880968 WHERE order_id = 1;
UPDATE Store SET balance = balance + 1880968 WHERE store_id = 1;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at) VALUES (7, 1, 0, 'Jalan Rajawali Timur No. 48, Langsa, Banten 58713', 'approved', '2025-01-09 08:29:05', '2025-03-10 21:17:45');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (2, 5, 3, 423402, 1270206);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (2, 3, 1, 359164, 359164);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (2, 3, 1, 359164, 359164);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (2, 9, 3, 36101, 108303);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (2, 5, 3, 423402, 1270206);
UPDATE "Order" SET total_price = 3367043 WHERE order_id = 2;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at) VALUES (2, 4, 0, 'Gg. Waringin No. 3, Banda Aceh, KU 26084', 'approved', '2025-08-21 05:02:55', '2025-08-23 14:58:01');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (3, 34, 1, 463175, 463175);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (3, 32, 2, 16655, 33310);
UPDATE "Order" SET total_price = 496485 WHERE order_id = 3;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, reject_reason) VALUES (16, 5, 0, 'Jalan Cikapayang No. 83, Tanjungbalai, Sumatera Selatan 60482', 'rejected', '2025-10-17 12:42:05', '2025-10-25 05:05:57', 'Minus tempore voluptates iure fugit.');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (4, 41, 3, 230428, 691284);
UPDATE "Order" SET total_price = 691284 WHERE order_id = 4;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time, received_at) VALUES (10, 4, 0, 'Jl. Jamika No. 017, Depok, RI 86405', 'received', '2025-05-15 11:33:44', '2025-09-26 12:06:01', '2025-09-26 14:51:11', '2025-10-08 11:14:27');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (5, 31, 3, 339549, 1018647);
UPDATE "Order" SET total_price = 1018647 WHERE order_id = 5;
UPDATE Store SET balance = balance + 1018647 WHERE store_id = 4;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time, received_at) VALUES (1, 5, 0, 'Gg. Ir. H. Djuanda No. 4, Prabumulih, Nusa Tenggara Timur 71339', 'received', '2025-04-13 21:06:17', '2025-05-27 20:00:45', '2025-07-20 19:12:54', '2025-10-09 05:06:26');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (6, 50, 3, 264164, 792492);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (6, 47, 2, 52716, 105432);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (6, 46, 3, 337398, 1012194);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (6, 45, 2, 388263, 776526);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (6, 49, 3, 1698, 5094);
UPDATE "Order" SET total_price = 2691738 WHERE order_id = 6;
UPDATE Store SET balance = balance + 2691738 WHERE store_id = 5;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, reject_reason) VALUES (6, 5, 0, 'Jl. Abdul Muis No. 6, Tasikmalaya, JT 26487', 'rejected', '2025-05-31 06:20:24', '2025-08-20 20:33:43', 'Ratione ad vero alias consequatur.');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (7, 45, 3, 388263, 1164789);
UPDATE "Order" SET total_price = 1164789 WHERE order_id = 7;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (10, 2, 0, 'Jl. Jamika No. 017, Depok, RI 86405', 'waiting_approval', '2025-10-11 03:00:37');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (8, 18, 3, 303374, 910122);
UPDATE "Order" SET total_price = 910122 WHERE order_id = 8;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, reject_reason) VALUES (10, 2, 0, 'Jl. Jamika No. 017, Depok, RI 86405', 'rejected', '2025-06-19 03:09:44', '2025-09-15 08:45:45', 'Dolore maiores ratione.');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (9, 14, 2, 288118, 576236);
UPDATE "Order" SET total_price = 576236 WHERE order_id = 9;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, reject_reason) VALUES (3, 1, 0, 'Jalan Joyoboyo No. 2, Depok, KR 26969', 'rejected', '2025-06-05 03:25:58', '2025-08-14 22:53:51', 'Distinctio sapiente maiores quis ipsum atque.');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (10, 9, 1, 36101, 36101);
UPDATE "Order" SET total_price = 36101 WHERE order_id = 10;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (9, 3, 0, 'Jl. Indragiri No. 97, Bengkulu, DKI Jakarta 47886', 'waiting_approval', '2025-07-31 18:28:02');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (11, 22, 1, 138068, 138068);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (11, 28, 3, 367208, 1101624);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (11, 24, 1, 258195, 258195);
UPDATE "Order" SET total_price = 1497887 WHERE order_id = 11;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time, received_at) VALUES (10, 1, 0, 'Jl. Jamika No. 017, Depok, RI 86405', 'received', '2025-07-25 01:26:15', '2025-10-16 12:40:01', '2025-10-24 11:38:04', '2025-10-26 15:46:46');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (12, 7, 1, 100836, 100836);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (12, 7, 2, 100836, 201672);
UPDATE "Order" SET total_price = 302508 WHERE order_id = 12;
UPDATE Store SET balance = balance + 302508 WHERE store_id = 1;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at) VALUES (10, 4, 0, 'Jl. Jamika No. 017, Depok, RI 86405', 'approved', '2025-01-14 08:15:29', '2025-09-09 18:38:26');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (13, 39, 1, 467648, 467648);
UPDATE "Order" SET total_price = 467648 WHERE order_id = 13;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, reject_reason) VALUES (2, 4, 0, 'Gg. Waringin No. 3, Banda Aceh, KU 26084', 'rejected', '2025-02-14 17:42:19', '2025-10-11 06:12:17', 'Ducimus itaque nostrum quisquam molestias atque.');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (14, 36, 3, 496304, 1488912);
UPDATE "Order" SET total_price = 1488912 WHERE order_id = 14;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at) VALUES (18, 4, 0, 'Jl. Soekarno Hatta No. 40, Bima, Jambi 57307', 'approved', '2025-09-24 07:43:17', '2025-10-10 14:24:46');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (15, 33, 3, 337718, 1013154);
UPDATE "Order" SET total_price = 1013154 WHERE order_id = 15;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time) VALUES (16, 3, 0, 'Jalan Cikapayang No. 83, Tanjungbalai, Sumatera Selatan 60482', 'on_delivery', '2025-06-29 21:12:27', '2025-08-06 19:53:03', '2025-10-02 13:25:25');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (16, 25, 2, 247316, 494632);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (16, 29, 1, 261432, 261432);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (16, 24, 3, 258195, 774585);
UPDATE "Order" SET total_price = 1530649 WHERE order_id = 16;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time, received_at) VALUES (9, 4, 0, 'Jl. Indragiri No. 97, Bengkulu, DKI Jakarta 47886', 'received', '2025-07-31 22:50:12', '2025-10-19 22:30:44', '2025-10-24 08:53:25', '2025-10-25 19:04:59');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (17, 38, 3, 198853, 596559);
UPDATE "Order" SET total_price = 596559 WHERE order_id = 17;
UPDATE Store SET balance = balance + 596559 WHERE store_id = 4;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (18, 2, 0, 'Jl. Soekarno Hatta No. 40, Bima, Jambi 57307', 'waiting_approval', '2025-01-21 20:54:34');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (18, 18, 2, 303374, 606748);
UPDATE "Order" SET total_price = 606748 WHERE order_id = 18;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time) VALUES (15, 4, 0, 'Jl. PHH. Mustofa No. 883, Mojokerto, Kalimantan Utara 19468', 'on_delivery', '2025-06-04 08:25:45', '2025-08-10 17:28:21', '2025-09-16 13:57:33');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (19, 38, 1, 198853, 198853);
UPDATE "Order" SET total_price = 198853 WHERE order_id = 19;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at) VALUES (13, 5, 0, 'Gg. Dipenogoro No. 6, Probolinggo, AC 59712', 'approved', '2025-06-06 21:11:57', '2025-08-03 21:18:16');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (20, 42, 3, 241023, 723069);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (20, 47, 3, 52716, 158148);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (20, 49, 3, 1698, 5094);
UPDATE "Order" SET total_price = 886311 WHERE order_id = 20;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, delivery_time, received_at) VALUES (12, 1, 0, 'Jl. Jamika No. 245, Pekalongan, Kepulauan Bangka Belitung 58343', 'received', '2025-01-31 15:17:02', '2025-04-16 16:45:45', '2025-06-20 01:23:32', '2025-06-24 17:55:04');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (21, 3, 3, 359164, 1077492);
UPDATE "Order" SET total_price = 1077492 WHERE order_id = 21;
UPDATE Store SET balance = balance + 1077492 WHERE store_id = 1;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at) VALUES (14, 5, 0, 'Jl. Pasteur No. 4, Sungai Penuh, ST 73415', 'approved', '2025-04-22 14:41:54', '2025-10-05 02:59:06');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (22, 44, 3, 106690, 320070);
UPDATE "Order" SET total_price = 320070 WHERE order_id = 22;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at) VALUES (2, 4, 0, 'Gg. Waringin No. 3, Banda Aceh, KU 26084', 'approved', '2025-08-13 17:06:58', '2025-10-04 10:40:42');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (23, 33, 1, 337718, 337718);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (23, 37, 3, 365904, 1097712);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (23, 37, 1, 365904, 365904);
UPDATE "Order" SET total_price = 1801334 WHERE order_id = 23;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (8, 3, 0, 'Jalan Jakarta No. 85, Palopo, KB 36658', 'waiting_approval', '2025-10-07 00:29:08');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (24, 24, 2, 258195, 516390);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (24, 23, 3, 478113, 1434339);
UPDATE "Order" SET total_price = 1950729 WHERE order_id = 24;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, confirmed_at, reject_reason) VALUES (11, 3, 0, 'Jl. Joyoboyo No. 93, Sungai Penuh, Maluku Utara 74380', 'rejected', '2025-01-16 17:33:13', '2025-06-07 05:40:14', 'Corrupti iste aspernatur aliquid doloremque.');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (25, 30, 3, 209326, 627978);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (25, 23, 3, 478113, 1434339);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (25, 26, 3, 324905, 974715);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (25, 25, 2, 247316, 494632);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (25, 28, 2, 367208, 734416);
UPDATE "Order" SET total_price = 4266080 WHERE order_id = 25;