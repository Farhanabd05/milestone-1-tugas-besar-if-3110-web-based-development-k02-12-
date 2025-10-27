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
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer1@nimon.com', 'hashed_password', 'BUYER', 'Yani Nashiruddin', 'Gg. Jamika No. 491, Dumai, MA 77207', 18685270);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer2@nimon.com', 'hashed_password', 'BUYER', 'Wulan Zulaika', 'Gang Jakarta No. 304, Manado, JK 79822', 11730180);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer3@nimon.com', 'hashed_password', 'BUYER', 'Danuja Mardhiyah', 'Gg. Erlangga No. 962, Sabang, SR 89386', 16331500);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer4@nimon.com', 'hashed_password', 'BUYER', 'Viman Budiyanto', 'Gang Joyoboyo No. 285, Batam, BA 11558', 17098630);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer5@nimon.com', 'hashed_password', 'BUYER', 'Samiah Anggriawan', 'Gg. Joyoboyo No. 51, Lubuklinggau, BE 65999', 19919250);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer6@nimon.com', 'hashed_password', 'BUYER', 'Violet Laksita, S.E.', 'Gg. R.E Martadinata No. 538, Medan, BA 65281', 19123340);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer7@nimon.com', 'hashed_password', 'BUYER', 'Suci Suryatmi', 'Jl. Ciumbuleuit No. 416, Bukittinggi, KI 77267', 16297850);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer8@nimon.com', 'hashed_password', 'BUYER', 'Ir. Tomi Marbun', 'Gg. Siliwangi No. 87, Sabang, Papua 06572', 13780980);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer9@nimon.com', 'hashed_password', 'BUYER', 'Kamila Prakasa', 'Gg. Ciwastra No. 4, Pematangsiantar, SN 28577', 6309190);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer10@nimon.com', 'hashed_password', 'BUYER', 'Ikin Hariyah', 'Jl. S. Parman No. 017, Kota Administrasi Jakarta Timur, Nusa Tenggara Barat 84195', 3202010);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer11@nimon.com', 'hashed_password', 'BUYER', 'Puti Citra Sihombing', 'Gg. Bangka Raya No. 458, Bitung, Sulawesi Tengah 91715', 1557780);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer12@nimon.com', 'hashed_password', 'BUYER', 'Caraka Prastuti', 'Gg. Sukabumi No. 14, Kota Administrasi Jakarta Timur, Bali 57363', 11601230);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer13@nimon.com', 'hashed_password', 'BUYER', 'drg. Irsad Handayani', 'Gg. Moch. Ramdan No. 398, Bima, Kepulauan Bangka Belitung 25276', 16729620);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer14@nimon.com', 'hashed_password', 'BUYER', 'Gabriella Agustina', 'Gang Antapani Lama No. 86, Surakarta, MU 43416', 15149750);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer15@nimon.com', 'hashed_password', 'BUYER', 'Betania Budiman', 'Gang Indragiri No. 4, Magelang, Bengkulu 87555', 5484890);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer16@nimon.com', 'hashed_password', 'BUYER', 'Dr. Jasmani Situmorang, S.IP', 'Gang Setiabudhi No. 635, Kediri, DKI Jakarta 58004', 7454960);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer17@nimon.com', 'hashed_password', 'BUYER', 'Chandra Tamba, S.E.', 'Gg. Pacuan Kuda No. 57, Bandung, SN 10825', 11474030);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer18@nimon.com', 'hashed_password', 'BUYER', 'Akarsana Zulaika', 'Jalan Laswi No. 1, Bandung, Lampung 68816', 17655500);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer19@nimon.com', 'hashed_password', 'BUYER', 'Salsabila Hasanah, S.Gz', 'Jalan Jakarta No. 5, Palopo, Sulawesi Selatan 73759', 19789660);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('buyer20@nimon.com', 'hashed_password', 'BUYER', 'Cahyadi Agustina', 'Gang Tebet Barat Dalam No. 880, Ternate, Kepulauan Riau 54189', 3394060);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller21@nimon.com', 'hashed_password', 'SELLER', 'Dr. Ilyas Hidayanto, S.Sos', 'Jl. Kebonjati No. 28, Payakumbuh, Bengkulu 18522', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller22@nimon.com', 'hashed_password', 'SELLER', 'Wage Prastuti', 'Jalan Sadang Serang No. 06, Bima, Maluku 75436', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller23@nimon.com', 'hashed_password', 'SELLER', 'Adikara Susanti', 'Gang Stasiun Wonokromo No. 5, Sawahlunto, SB 90371', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller24@nimon.com', 'hashed_password', 'SELLER', 'Karman Salahudin', 'Gg. Peta No. 44, Sukabumi, Sumatera Utara 50748', 0);
INSERT INTO Users (email, password, role, name, address, balance) VALUES ('seller25@nimon.com', 'hashed_password', 'SELLER', 'Jasmani Hidayat', 'Jl. Waringin No. 234, Kendari, JT 52341', 0);

--- 3. TOKO (MILIK SELLER) ---
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (21, 'PD Wijaya (Persero) Tbk', '<b>Upgradable interactive framework</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (22, 'CV Wijayanti Puspita (Persero) Tbk', '<b>Extended national moderator</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (23, 'UD Kusumo Maheswara (Persero) Tbk', '<b>Inverse zero-defect concept</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (24, 'UD Mustofa Nurdiyanti', '<b>Total foreground moratorium</b>', '/images/store/fake_logo.png', 0);
INSERT INTO Store (user_id, store_name, store_description, store_logo_path, balance) VALUES (25, 'PD Farida Marbun', '<b>Focused static leverage</b>', '/images/store/fake_logo.png', 0);

--- 4. PRODUK (MILIK TOKO) ---
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Cultivate Efficient Infrastructures', 'Sed nemo quisquam nulla veritatis cupiditate vero. Soluta quis a ducimus possimus cum.
Inventore ea at. Saepe magni dolorum fuga.', 436836, 44, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Unleash Enterprise Users', 'Ipsum natus consequuntur aliquid in expedita magnam quibusdam. Doloribus similique quas quam quas laborum.
Libero delectus deserunt voluptates laudantium quo. Eos rem recusandae assumenda.', 174486, 18, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Enable Interactive Interfaces', 'Adipisci iure quisquam quam. Fuga quae magnam in dolore delectus.
Sed reprehenderit cumque fugit maiores quod amet. Debitis illo quae placeat in dolore. Fugit dolores eos sequi.', 451547, 70, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Deploy Open-Source E-Business', 'Minus voluptatibus inventore numquam laborum molestias. Cum autem illum est molestiae minima dolorem corporis.', 398880, 130, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Utilize Customized Functionalities', 'Laborum ducimus dolor. Ipsum dicta non culpa labore.
Reprehenderit iusto sed aliquam. Culpa sunt eveniet expedita. Necessitatibus corrupti natus sed id molestias.', 264964, 183, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Repurpose Sticky Synergies', 'Expedita cumque quaerat eum. Quos doloremque deserunt omnis.
Reiciendis ab consequuntur assumenda molestias. Quaerat fugit molestiae pariatur officiis molestias. Est id nostrum.', 165328, 96, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Synthesize Enterprise Applications', 'Repudiandae minus laborum. Minus corporis molestias libero amet excepturi.
Molestias corrupti ad iusto ratione. Nobis quae rem eveniet saepe voluptates eligendi.', 179462, 187, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Envisioneer Transparent E-Commerce', 'Impedit deserunt numquam rerum pariatur. Saepe labore quos dolorum reiciendis. Animi architecto perspiciatis vero aliquam facilis.
In at explicabo eaque mollitia corrupti. Ad similique ipsa.', 457829, 4, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Engineer Viral Metrics', 'Provident quibusdam atque consequuntur soluta voluptas aliquam quae. Suscipit saepe similique maiores dolorum vitae quae iste. Omnis vero facilis qui labore ducimus.', 205727, 81, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (1, 'Syndicate Proactive Convergence', 'Atque necessitatibus quis ullam incidunt autem. Hic eum recusandae nisi repellendus. Eveniet voluptate ex dolores architecto.', 449732, 179, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Unleash Clicks-And-Mortar Content', 'Accusamus vero harum neque nostrum eveniet culpa possimus. Natus nihil aliquid doloremque sapiente.
Alias magni id. Unde placeat nulla tempora ea ad id atque. Illo praesentium soluta non.', 178703, 187, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Innovate Mission-Critical Web Services', 'Adipisci illum occaecati quo velit. Ullam totam nobis. Impedit repellendus doloribus officiis earum.', 493444, 86, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Grow Intuitive Vortals', 'Esse id distinctio dolore ipsa quam unde. Magnam ducimus consequuntur quos.', 293213, 91, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Deliver Leading-Edge Paradigms', 'Sit odit aut at. Repellat deserunt ullam laboriosam magnam vero tempora. Quasi adipisci itaque nam quam nam. Possimus atque fugit sapiente.', 407104, 163, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Facilitate Rich Web Services', 'Sunt asperiores eum voluptate optio tenetur. Voluptatum suscipit et quisquam esse fuga.', 47018, 43, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Strategize Web-Enabled Synergies', 'Quod dignissimos tempora totam omnis ut aperiam. Nostrum sequi doloremque quo architecto. Quisquam est voluptas praesentium sapiente nisi ab. Doloribus omnis autem non corrupti.', 261654, 46, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Facilitate 24/7 E-Services', 'Repudiandae aperiam omnis quam corrupti. Praesentium rerum aliquam repellendus. Veniam accusamus unde in sit maiores.
Dolores neque consequatur voluptatum. Voluptates soluta quia sed labore.', 247243, 86, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Utilize One-To-One E-Services', 'Fuga minus veniam animi ipsum porro dicta.
Vitae quod non cumque illum. Ab commodi sequi. Ea ipsa quaerat repellat ullam. Quis quisquam numquam cumque ad voluptatum exercitationem.', 370512, 126, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Synthesize Innovative Paradigms', 'Sapiente sunt dignissimos hic sit itaque aspernatur minus. Facilis ipsa saepe saepe.
Recusandae soluta facere placeat. Ea quaerat sint praesentium. Quas quisquam quae sed fugit ad minus.', 367177, 6, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (2, 'Strategize User-Centric Interfaces', 'Hic unde delectus. Magni totam totam debitis atque. Distinctio at excepturi iste eveniet nostrum. Quidem autem quia et dignissimos.', 483950, 116, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Redefine One-To-One Architectures', 'Voluptates a exercitationem voluptatem. Odio temporibus similique ipsum dignissimos ut modi nisi. Rerum praesentium adipisci commodi natus. Cum quis ab laudantium reprehenderit porro.', 97308, 143, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Strategize Compelling Metrics', 'Nostrum explicabo illum magni voluptates est expedita. Eligendi incidunt cumque esse reprehenderit mollitia. Vel praesentium quas sint praesentium illum ex accusantium.', 257672, 72, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Exploit Scalable E-Markets', 'Asperiores temporibus natus nobis nemo voluptatem eius. Aliquam eos perspiciatis. Quae vero pariatur ea praesentium veniam. Dolorum possimus porro.', 131423, 99, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Matrix Cross-Media Web-Readiness', 'Unde expedita repellat velit veritatis maiores ex. Aspernatur aliquid ex ratione.', 3297, 60, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Seize Cross-Media E-Markets', 'Quam itaque repellat velit eum. Quod vitae provident occaecati hic autem. Excepturi mollitia illo.
A beatae hic mollitia. Veniam quae cupiditate laboriosam. Similique sequi illo officia ab mollitia.', 323500, 114, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Enhance Out-Of-The-Box Networks', 'Aperiam id quia laboriosam officiis magni.
Voluptatibus assumenda asperiores eius nihil a iure. A veritatis iure. Libero quae laudantium fugit soluta cupiditate.', 24292, 141, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Utilize Best-Of-Breed Functionalities', 'Expedita dicta maxime debitis nesciunt pariatur. Et inventore ratione consequatur provident amet fugiat.
Ipsam et minus magnam voluptatibus. Est excepturi corporis quae perspiciatis ullam.', 335669, 48, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Syndicate World-Class Convergence', 'Quos maxime quidem rerum assumenda dolore labore at. Nesciunt voluptas animi.', 308202, 99, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Re-Intermediate Wireless Supply-Chains', 'Consequuntur ipsam eos sed deserunt optio saepe aliquam. Quibusdam omnis voluptatibus quia.', 431068, 63, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (3, 'Unleash Turn-Key Eyeballs', 'Reiciendis magnam deserunt aspernatur ducimus accusantium itaque asperiores. Architecto incidunt in adipisci.', 49909, 118, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Whiteboard Efficient Models', 'Illum facere quam ea. Assumenda maiores esse voluptas commodi architecto. Odit accusantium explicabo nostrum tenetur.', 261448, 43, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Leverage Innovative Schemas', 'At voluptatem deserunt quasi est iure molestias. Facilis veniam laudantium est suscipit dolore corporis.
Mollitia occaecati velit expedita.', 89822, 10, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Engineer Clicks-And-Mortar E-Business', 'Enim eveniet totam odit rerum doloribus asperiores. Repellendus accusantium molestiae.
Totam alias quis similique. Neque dolore adipisci maxime excepturi est eligendi.', 154867, 115, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Reinvent Plug-And-Play Models', 'Explicabo sunt incidunt corrupti sequi velit.
Nesciunt aliquam deserunt iste odio magni. Velit maxime quod distinctio unde repudiandae.', 135814, 125, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Enhance Transparent Technologies', 'Est quisquam fugit alias. Non quasi cupiditate corporis repellendus totam molestiae.
Doloremque minima natus cum soluta aspernatur molestiae. A dicta expedita veritatis.', 300289, 190, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Repurpose Enterprise Markets', 'Similique architecto accusantium facilis aliquam. Laudantium eum eius reprehenderit. Dolorum maiores corrupti sunt.
Blanditiis aut alias quasi cumque fugiat.', 405225, 88, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Repurpose Best-Of-Breed Convergence', 'Dolor aliquid voluptates. Sequi itaque quasi ea facilis dicta. Delectus iste occaecati fuga nam.', 210339, 77, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Whiteboard Front-End Portals', 'Incidunt dicta molestias exercitationem similique natus repudiandae. Nihil similique maxime quasi eligendi distinctio cum aperiam. Harum odit provident ab tempora laboriosam debitis.', 171475, 10, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Integrate Bleeding-Edge Mindshare', 'Impedit repellendus eius itaque esse. Ullam animi non sequi reprehenderit dolores.
Numquam illo minus atque iure ipsa dolor. Veniam eveniet totam earum tenetur ullam.', 30918, 3, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (4, 'Revolutionize Extensible Markets', 'Harum soluta magni eius voluptas provident. Magnam occaecati molestiae nisi. Tempore doloribus tempore.', 117974, 65, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Orchestrate Holistic Paradigms', 'Consequuntur molestias corrupti excepturi eos. Quaerat sed possimus labore in voluptas consequuntur.', 384733, 116, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Productize Value-Added Eyeballs', 'Suscipit eos deserunt est iure impedit. Eligendi laborum quasi facilis accusantium earum nobis. Animi magnam consequatur non.', 309744, 156, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Engage Intuitive E-Tailers', 'Nobis earum aliquid quis ad ad impedit. Numquam magnam sint.
Iusto fugit ab vitae. Sed repellat eum tempora fugiat.', 327113, 60, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Extend Bricks-And-Clicks Roi', 'Et ab maxime vitae nobis hic vel. Porro quidem distinctio minus.
Libero esse quia expedita sint accusantium praesentium dolore.', 391462, 98, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Unleash Rich Technologies', 'Sequi praesentium eius ipsam in. Provident quam at deleniti fuga sequi inventore non.
Dolorum illum deserunt eligendi dignissimos odit. Consectetur quibusdam ipsam eius ipsa.', 332783, 131, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Aggregate Holistic Users', 'Accusantium amet praesentium reprehenderit officiis aliquam.
Distinctio vero maiores voluptatum distinctio tempore. Architecto et quasi minus.
Quae exercitationem quis reprehenderit dolore.', 76691, 68, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Aggregate Killer Relationships', 'Eius quod tenetur. Nam maiores fugiat vel. Nemo possimus alias praesentium iste nobis.
Cum beatae quae facere quos.', 322008, 177, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Envisioneer Cross-Media Paradigms', 'Amet mollitia cum sint minus eveniet. Natus odit maiores sapiente unde illo dolore.', 126590, 178, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Enhance Holistic Action-Items', 'Cum distinctio officia sequi. Fugit praesentium debitis cupiditate vitae ad. Incidunt tempore beatae ipsam.', 454501, 10, '/images/products/fake_product.png');
INSERT INTO Product (store_id, product_name, description, price, stock, main_image_path) VALUES (5, 'Monetize Clicks-And-Mortar Supply-Chains', 'Deleniti voluptate molestiae odio odio nihil culpa reprehenderit. Quibusdam nobis dicta doloremque id ipsa. Ea quia aliquam ducimus vitae totam.', 28409, 166, '/images/products/fake_product.png');

--- 5. KATEGORI PRODUK ---
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 1);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 2);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 3);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 4);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 5);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 5);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 6);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 7);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 8);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 8);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 9);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 9);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 10);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 11);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 11);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 12);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 12);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 13);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 14);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 14);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 15);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 15);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 16);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 17);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 18);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 19);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 20);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 20);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 21);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 22);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 23);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 24);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 25);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 25);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 26);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 27);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 27);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 28);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 29);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 30);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 30);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 31);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 31);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 32);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 33);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 34);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 34);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 35);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 35);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 36);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 37);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 37);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 38);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 39);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 39);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 40);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 41);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 41);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 42);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 42);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 43);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 43);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 44);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 44);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 45);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 46);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 46);
INSERT INTO Category_Item (category_id, product_id) VALUES (5, 47);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 48);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 48);
INSERT INTO Category_Item (category_id, product_id) VALUES (3, 49);
INSERT INTO Category_Item (category_id, product_id) VALUES (4, 49);
INSERT INTO Category_Item (category_id, product_id) VALUES (1, 50);
INSERT INTO Category_Item (category_id, product_id) VALUES (2, 50);

--- 6. ISI KERANJANG (CART) ---
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (2, 33, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (10, 36, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (11, 48, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (3, 31, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (8, 47, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (1, 41, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (11, 35, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (18, 36, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (20, 14, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (1, 15, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (15, 19, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (15, 7, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (17, 14, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (8, 45, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (15, 5, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (2, 38, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (17, 2, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (3, 27, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (5, 7, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (6, 43, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (18, 35, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (4, 45, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (11, 25, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (18, 22, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (8, 43, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (13, 10, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (12, 10, 3);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (20, 46, 2);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (8, 27, 1);
INSERT INTO Cart_Item (buyer_id, product_id, quantity) VALUES (10, 19, 3);

--- 7. RIWAYAT PESANAN (ORDER) ---
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at, delivery_time) -- delivery_time di sini
VALUES (13, 5, 0, 'Gg. Moch. Ramdan No. 398, Bima, Kepulauan Bangka Belitung 25276', 'on_delivery', '2025-06-29 21:54:38', '2025-07-05 12:00:00'); -- tanggal lewat di sini
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (1, 48, 2, 126590, 253180);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (1, 42, 1, 309744, 309744);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (1, 45, 3, 332783, 998349);
UPDATE "Order" SET total_price = 1561273 WHERE order_id = 1;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (15, 2, 0, 'Gang Indragiri No. 4, Magelang, Bengkulu 87555', 'approved', '2025-06-05 15:29:27');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (2, 13, 3, 293213, 879639);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (2, 17, 1, 247243, 247243);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (2, 19, 3, 367177, 1101531);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (2, 13, 2, 293213, 586426);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (2, 12, 3, 493444, 1480332);
UPDATE "Order" SET total_price = 4295171 WHERE order_id = 2;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (5, 3, 0, 'Gg. Joyoboyo No. 51, Lubuklinggau, BE 65999', 'on_delivery', '2025-05-07 14:22:03');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (3, 27, 3, 335669, 1007007);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (3, 21, 1, 97308, 97308);
UPDATE "Order" SET total_price = 1104315 WHERE order_id = 3;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (19, 5, 0, 'Jalan Jakarta No. 5, Palopo, Sulawesi Selatan 73759', 'approved', '2025-09-30 22:19:08');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (4, 50, 2, 28409, 56818);
UPDATE "Order" SET total_price = 56818 WHERE order_id = 4;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (4, 1, 0, 'Gang Joyoboyo No. 285, Batam, BA 11558', 'rejected', '2025-04-19 09:36:27');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (5, 6, 2, 165328, 330656);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (5, 7, 1, 179462, 179462);
UPDATE "Order" SET total_price = 510118 WHERE order_id = 5;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (3, 2, 0, 'Gg. Erlangga No. 962, Sabang, SR 89386', 'approved', '2025-09-26 08:27:46');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (6, 20, 3, 483950, 1451850);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (6, 13, 2, 293213, 586426);
UPDATE "Order" SET total_price = 2038276 WHERE order_id = 6;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (4, 3, 0, 'Gang Joyoboyo No. 285, Batam, BA 11558', 'waiting_approval', '2025-07-03 01:50:17');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (7, 24, 2, 3297, 6594);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (7, 26, 1, 24292, 24292);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (7, 28, 3, 308202, 924606);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (7, 28, 2, 308202, 616404);
UPDATE "Order" SET total_price = 1571896 WHERE order_id = 7;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (1, 4, 0, 'Gg. Jamika No. 491, Dumai, MA 77207', 'rejected', '2025-10-13 11:50:18');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (8, 34, 2, 135814, 271628);
UPDATE "Order" SET total_price = 271628 WHERE order_id = 8;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (1, 1, 0, 'Gg. Jamika No. 491, Dumai, MA 77207', 'on_delivery', '2025-03-08 23:43:46');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (9, 6, 1, 165328, 165328);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (9, 8, 2, 457829, 915658);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (9, 6, 2, 165328, 330656);
UPDATE "Order" SET total_price = 1411642 WHERE order_id = 9;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (13, 1, 0, 'Gg. Moch. Ramdan No. 398, Bima, Kepulauan Bangka Belitung 25276', 'rejected', '2025-10-23 10:15:38');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (10, 9, 2, 205727, 411454);
UPDATE "Order" SET total_price = 411454 WHERE order_id = 10;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (10, 2, 0, 'Jl. S. Parman No. 017, Kota Administrasi Jakarta Timur, Nusa Tenggara Barat 84195', 'received', '2025-05-15 21:45:46');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (11, 13, 1, 293213, 293213);
UPDATE "Order" SET total_price = 293213 WHERE order_id = 11;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (16, 1, 0, 'Gang Setiabudhi No. 635, Kediri, DKI Jakarta 58004', 'waiting_approval', '2025-07-21 10:26:34');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (12, 2, 2, 174486, 348972);
UPDATE "Order" SET total_price = 348972 WHERE order_id = 12;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (15, 1, 0, 'Gang Indragiri No. 4, Magelang, Bengkulu 87555', 'approved', '2025-02-15 10:35:21');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (13, 10, 1, 449732, 449732);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (13, 5, 3, 264964, 794892);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (13, 1, 2, 436836, 873672);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (13, 7, 1, 179462, 179462);
UPDATE "Order" SET total_price = 2297758 WHERE order_id = 13;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (20, 4, 0, 'Gang Tebet Barat Dalam No. 880, Ternate, Kepulauan Riau 54189', 'waiting_approval', '2025-01-23 17:00:57');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (14, 36, 1, 405225, 405225);
UPDATE "Order" SET total_price = 405225 WHERE order_id = 14;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (9, 1, 0, 'Gg. Ciwastra No. 4, Pematangsiantar, SN 28577', 'received', '2025-01-22 22:08:28');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (15, 4, 1, 398880, 398880);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (15, 9, 1, 205727, 205727);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (15, 10, 1, 449732, 449732);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (15, 3, 3, 451547, 1354641);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (15, 6, 1, 165328, 165328);
UPDATE "Order" SET total_price = 2574308 WHERE order_id = 15;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (13, 1, 0, 'Gg. Moch. Ramdan No. 398, Bima, Kepulauan Bangka Belitung 25276', 'waiting_approval', '2025-05-15 08:59:41');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (16, 2, 1, 174486, 174486);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (16, 9, 3, 205727, 617181);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (16, 4, 2, 398880, 797760);
UPDATE "Order" SET total_price = 1589427 WHERE order_id = 16;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (13, 2, 0, 'Gg. Moch. Ramdan No. 398, Bima, Kepulauan Bangka Belitung 25276', 'waiting_approval', '2025-04-03 10:29:28');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (17, 14, 2, 407104, 814208);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (17, 11, 2, 178703, 357406);
UPDATE "Order" SET total_price = 1171614 WHERE order_id = 17;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (7, 3, 0, 'Jl. Ciumbuleuit No. 416, Bukittinggi, KI 77267', 'waiting_approval', '2025-04-14 04:54:38');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (18, 27, 2, 335669, 671338);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (18, 26, 1, 24292, 24292);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (18, 21, 3, 97308, 291924);
UPDATE "Order" SET total_price = 987554 WHERE order_id = 18;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (20, 4, 0, 'Gang Tebet Barat Dalam No. 880, Ternate, Kepulauan Riau 54189', 'received', '2025-01-28 23:35:28');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (19, 38, 3, 171475, 514425);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (19, 36, 2, 405225, 810450);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (19, 34, 3, 135814, 407442);
UPDATE "Order" SET total_price = 1732317 WHERE order_id = 19;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (15, 5, 0, 'Gang Indragiri No. 4, Magelang, Bengkulu 87555', 'approved', '2025-09-07 14:40:30');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (20, 42, 2, 309744, 619488);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (20, 47, 3, 322008, 966024);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (20, 46, 2, 76691, 153382);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (20, 46, 2, 76691, 153382);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (20, 45, 3, 332783, 998349);
UPDATE "Order" SET total_price = 2890625 WHERE order_id = 20;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (20, 1, 0, 'Gang Tebet Barat Dalam No. 880, Ternate, Kepulauan Riau 54189', 'waiting_approval', '2025-06-07 07:01:57');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (21, 2, 1, 174486, 174486);
UPDATE "Order" SET total_price = 174486 WHERE order_id = 21;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (5, 5, 0, 'Gg. Joyoboyo No. 51, Lubuklinggau, BE 65999', 'approved', '2025-10-26 18:22:41');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (22, 42, 2, 309744, 619488);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (22, 43, 1, 327113, 327113);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (22, 50, 2, 28409, 56818);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (22, 42, 2, 309744, 619488);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (22, 44, 2, 391462, 782924);
UPDATE "Order" SET total_price = 2405831 WHERE order_id = 22;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (12, 4, 0, 'Gg. Sukabumi No. 14, Kota Administrasi Jakarta Timur, Bali 57363', 'waiting_approval', '2025-02-03 22:06:17');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (23, 33, 1, 154867, 154867);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (23, 36, 2, 405225, 810450);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (23, 37, 1, 210339, 210339);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (23, 35, 1, 300289, 300289);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (23, 35, 2, 300289, 600578);
UPDATE "Order" SET total_price = 2076523 WHERE order_id = 23;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (5, 4, 0, 'Gg. Joyoboyo No. 51, Lubuklinggau, BE 65999', 'rejected', '2025-08-23 11:49:14');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (24, 35, 3, 300289, 900867);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (24, 39, 2, 30918, 61836);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (24, 40, 1, 117974, 117974);
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (24, 40, 1, 117974, 117974);
UPDATE "Order" SET total_price = 1198651 WHERE order_id = 24;
INSERT INTO "Order" (buyer_id, store_id, total_price, shipping_address, status, created_at) VALUES (14, 1, 0, 'Gang Antapani Lama No. 86, Surakarta, MU 43416', 'on_delivery', '2025-06-03 17:31:01');
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_order, subtotal) VALUES (25, 5, 3, 264964, 794892);
UPDATE "Order" SET total_price = 794892 WHERE order_id = 25;