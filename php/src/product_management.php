<?php
session_start();

if (!isset($_SESSION['user_id']) || $_SESSION['role'] !== 'SELLER') {
    header('Location: /login.php');
    exit;
}

$host = 'database'; $port = '5432'; $dbname = 'nimonspedia'; $user = 'user'; $password_db = 'password';
$dsn = "pgsql:host=$host;port=$port;dbname=$dbname;user=$user;password=$password_db";
$categories = [];
try {
    $pdo = new PDO($dsn);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $stmt = $pdo->query('SELECT category_id, name FROM Category ORDER BY name');
    $categories = $stmt->fetchAll(PDO::FETCH_ASSOC);
} catch (Exception $e) { }
?>

<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manajemen Produk</title>
    <script src="/public/product_management.js" defer></script>
    <style>
        body { font-family: sans-serif; margin: 2em; background-color: #f8f9fa; }
        .container { max-width: 1000px; margin: auto; background-color: #fff; padding: 20px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .header-actions { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
        .header-actions h1 { margin: 0; }
        .header-actions .btn-add { background-color: #28a745; color: white; padding: 10px 15px; text-decoration: none; border-radius: 5px; }
        .filters { display: flex; gap: 10px; margin-bottom: 20px; }
        .filters input, .filters select { padding: 8px; font-size: 1em; }
        
        #product-list table { width: 100%; border-collapse: collapse; }
        #product-list th, #product-list td { border: 1px solid #ddd; padding: 8px; text-align: left; vertical-align: middle; }
        #product-list th { background-color: #f4f4f4; }
        #product-list img { width: 50px; height: 50px; object-fit: cover; border-radius: 4px; }
        #product-list .actions a, #product-list .actions button {
            margin-right: 5px; padding: 5px 8px; text-decoration: none; cursor: pointer;
        }
        #product-list .actions .btn-edit { background-color: #007bff; color: white; border: none; border-radius: 4px; }
        #product-list .actions .btn-delete { background-color: #dc3545; color: white; border: none; border-radius: 4px; }
        
        #loading-indicator { font-style: italic; color: #888; text-align: center; padding: 20px; }
        #pagination-controls { text-align: center; margin-top: 20px; }
        #pagination-controls button, #pagination-controls span { margin: 0 5px; }
    </style>
</head>
<body>

    <div class="container">
        <div class="header-actions">
            <h1>Manajemen Produk</h1>
            <a href="/add_product.php" class="btn-add">Tambah Produk Baru</a>
        </div>

        <div class="filters">
            <input type="search" id="search-input" placeholder="Cari nama produk...">
            <select id="category-filter">
                <option value="0">Semua Kategori</option>
                <?php foreach ($categories as $category): ?>
                    <option value="<?php echo $category['category_id']; ?>">
                        <?php echo htmlspecialchars($category['name']); ?>
                    </option>
                <?php endforeach; ?>
            </select>
            <select id="sort-by">
                <option value="name_asc">Urutkan: Nama (A-Z)</option>
                <option value="name_desc">Urutkan: Nama (Z-A)</option>
                <option value="price_asc">Urutkan: Harga (Termurah)</option>
                <option value="price_desc">Urutkan: Harga (Termahal)</option>
                <option value="stock_asc">Urutkan: Stok (Tersedikit)</option>
                <option value="stock_desc">Urutkan: Stok (Terbanyak)</option>
            </select>
        </div>

        <div id="loading-indicator">Memuat produk...</div>
        
        <div id="product-list">
            </div>
        
        <div id="pagination-controls">
            </div>
    </div>

</body>
</html>