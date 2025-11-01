This is the README file for the project.
Follow the instructions on the specifications provided.

klo mau bisa ad product, harus jalanin ini:

# Di dalam container
docker exec -it milestone-1-tugas-besar-if-3110-web-based-development-k02-12-php-1 bash
chown -R www-data:www-data /var/www/html/public/uploads
chmod -R 755 /var/www/html/public/uploads

# untuk bonus yang advanced search

saya menambahkan atribut tag dan ts_vector pada tabel produk

tag itu tipenya array of text
ts_vector itu tipenya tsvector

kode yang berkaitan:

di get_discovery_product.php:
```php
if (!empty($search)) {
    // pake fts
    $searchFilter = "AND p.search_vector @@ plainto_tsquery('english', ?)";
    $params[] = $search;
}    
```

di sql:

```sql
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
```

penjelasan kode:
- saya menambahkan kolom tags sebagai array of text untuk menyimpan tag-tag produk
- saya menambahkan kolom search_vector sebagai tsvector untuk full-text search
- saya membuat function update_product_search_vector untuk mengupdate kolom search_vector setiap kali ada insert atau update pada tabel Product
- saya membuat trigger product_search_vector_update yang memanggil function tersebut setiap kali ada perubahan pada tabel Product
-- jadi pas insert atau update produk, kolom search_vector bakal otomatis keupdate sesuai isi dari product_name, description, dan tags

-- untuk search, saya menggunakan full-text search dengan mencocokkan search_vector dengan plainto_tsquery
-- yang diambil dari input pencarian user
-- jadi user bisa mencari produk berdasarkan nama, deskripsi, dan tag secara efisien


# untuk bonus yang export to csv di dashboard seller:
kode yang berkaitan:

get_dashboard_stats.php:

```php
// itung total produk unik (tdk termasuk yg soft deleted)
$stmt=$pdo->prepare('SELECT COUNT(product_id) FROM Product WHERE store_id = ? AND deleted_at  IS NULL');
$stmt->execute([$storeId]);
$stats['total_products']=(int)$stmt->fetchColumn();

// itung pending orders (waiting_approval ATAU approved)
$stmt = $pdo->prepare('SELECT COUNT(order_id) FROM "Order" WHERE store_id = ? AND status IN (?, ?)');
$stmt->execute([$storeId, 'waiting_approval', 'approved']);
$stats['pending_orders'] = (int)$stmt->fetchColumn();

// itung produk stok menipis (< 10 dan tidak soft deleted)
$stmt = $pdo->prepare('SELECT COUNT(product_id) FROM Product WHERE store_id = ? AND stock < 10 AND deleted_at IS NULL');
$stmt->execute([$storeId]);
$stats['low_stock_products'] = (int)$stmt->fetchColumn();

// itung total pesanan yang sudah diterima
$stmt = $pdo->prepare('SELECT COUNT(order_id) FROM "Order" WHERE store_id = ? AND status = ?');
$stmt->execute([$storeId, 'received']);
$stats['completed_orders'] = (int)$stmt->fetchColumn();

// itung produk stok habis (stock = 0 dan tidak soft deleted)
$stmt = $pdo->prepare('SELECT COUNT(product_id) FROM Product WHERE store_id = ? AND stock = 0 AND deleted_at IS NULL');
$stmt->execute([$storeId]);
$stats['out_of_stock_products'] = (int)$stmt->fetchColumn();

// itung total pesanan yang dibatalkan
$stmt = $pdo->prepare('SELECT COUNT(order_id) FROM "Order" WHERE store_id = ? AND status = ?');
$stmt->execute([$storeId, 'rejected']);
$stats['rejected_orders'] = (int)$stmt->fetchColumn();

$stmt = $pdo->prepare('SELECT COUNT(order_id) FROM "Order" WHERE store_id = ? AND status = ?');
$stmt->execute([$storeId, 'on_delivery']);
$stats['on_delivery_orders'] = (int)$stmt->fetchColumn();

// itung total pelanggan unik (berdasarkan order yang masuk)
$stmt = $pdo->prepare('SELECT COUNT(DISTINCT buyer_id) FROM "Order" WHERE store_id = ?');
$stmt->execute([$storeId]);
$stats['total_customers'] = (int)$stmt->fetchColumn();
    
```

dashboard.js:

```javascript
    function exportSummaryToCSV(stats) {
        if (!stats || !stats.store_info) {
            alert('Data statistik belum siap. Coba lagi beberapa saat.');
            return;
        }

        // header (Judul Kolom)
        let csvContent = "Metrik,Nilai\n"; // \n = baris baru

        // data Rangkuman Toko
        csvContent += `Nama Toko,"${stats.store_info.store_name}"\n`;
        csvContent += `Total Pendapatan,${stats.store_info.balance}\n`;
        
        // data Statistik
        csvContent += `Total Produk Aktif,${stats.total_products}\n`;
        csvContent += `Pesanan Pending,${stats.pending_orders}\n`;
        csvContent += `Produk Stok Menipis,${stats.low_stock_products}\n`;
        csvContent += `Pesanan Selesai,${stats.completed_orders}\n`;
        csvContent += `Produk Stok Habis,${stats.out_of_stock_products}\n`;
        csvContent += `Pesanan Ditolak,${stats.rejected_orders}\n`;
        csvContent += `Pesanan Sedang Dikirim,${stats.on_delivery_orders}\n`;
        csvContent += `Total Pelanggan,${stats.total_customers}\n`;

        // Buat file dan trigger download
        const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
        const link = document.createElement("a");
        const url = URL.createObjectURL(blob);
        link.setAttribute("href", url);
        
        // nama file yang dinamis, cth: Laporan_Toko_ABC_2025-11-01.csv
        const tgl = new Date().toISOString().split('T')[0]; // format YYYY-MM-DD
        const namaToko = stats.store_info.store_name.replace(/[^a-z0-9]/gi, '_'); // clean nama toko
        link.setAttribute("download", `Laporan_${namaToko}_${tgl}.csv`);
        
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
    }
```

penjelasan kode:
- di get_dashboard_stats.php, saya menambahkan beberapa query untuk menghitung statistik tambahan seperti total produk unik, pesanan pending, produk stok menipis, total pelanggan unik, dll.
- di dashboard.js, saya membuat fungsi exportSummaryToCSV yang mengubah data statistik menjadi format CSV dan memicu unduhan file CSV ketika tombol ekspor diklik.
- nama file CSV dibuat dinamis berdasarkan nama toko dan tanggal saat ini untuk memudahkan identifikasi laporan.# 
