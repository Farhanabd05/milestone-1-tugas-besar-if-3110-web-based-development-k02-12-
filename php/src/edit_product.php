<?php
session_start();

if (!isset($_SESSION['user_id']) || $_SESSION['role'] !== 'SELLER') {
    header('Location: /login.php');
    exit;
}

$product_id = isset($_GET['product_id']) ? (int)$_GET['product_id'] : null;
if (!$product_id) {
    die("Product ID tidak ditemukan di URL.");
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
    <title>Edit Produk</title>
    <link href="https://cdn.quilljs.com/1.3.6/quill.snow.css" rel="stylesheet">
    <script src="/public/edit_product.js" defer></script>
    <style>
        body { font-family: sans-serif; margin: 2em; }
        .form-container { border: 1px solid #ccc; padding: 20px; border-radius: 8px; }
        .form-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 5px; font-weight: bold; }
        input[type="text"], input[type="number"], select, textarea {
            width: 95%; padding: 10px; font-size: 1em; border: 1px solid #ddd;
        }
        input[type="file"] { padding: 10px; }
        #editor { height: 200px; }
        .button-group { margin-top: 20px; }
        .button-group button { padding: 10px 15px; font-size: 1em; cursor: pointer; }
        .button-group a { text-decoration: none; padding: 10px 15px; background-color: #eee; border: 1px solid #ccc; border-radius: 4px; }
        .error { color: red; font-weight: bold; }
        #current-image { max-width: 150px; display: block; margin-top: 10px; }
    </style>
</head>
<body>

    <h1>Edit Produk</h1>
    <p>Ubah detail produk Anda.</p>
    
    <div id="loading-message">Memuat data produk...</div>
    <div id="error-message" class="error" style="display: none;"></div>

    <div class="form-container" id="edit-form-container" style="display: none;">
        <form id="edit-product-form" action="/api/update_product_process.php" method="POST" enctype="multipart/form-data">
            
            <input type="hidden" name="product_id" id="product_id" value="<?php echo $product_id; ?>">

            <div class="form-group">
                <label for="product_name">Nama Produk:</label>
                <input type="text" id="product_name" name="product_name" required maxlength="200">
            </div>

            <div class="form-group">
                <label for="category">Kategori:</label>
                <select id="category" name="category_id" required>
                    <option value="" disabled>-- Pilih Kategori --</option>
                    <?php foreach ($categories as $category): ?>
                        <option value="<?php echo $category['category_id']; ?>">
                            <?php echo htmlspecialchars($category['name']); ?>
                        </option>
                    <?php endforeach; ?>
                </select>
            </div>

            <div class="form-group">
                <label>Deskripsi Produk:</label>
                <div id="editor"></div>
                <input type="hidden" name="description" id="description">
            </div>

            <div class="form-group">
                <label for="price">Harga (Rp):</label>
                <input type="number" id="price" name="price" required min="1000">
            </div>

            <div class="form-group">
                <label for="stock">Stok:</label>
                <input type="number" id="stock" name="stock" required min="0">
            </div>
            
            <div class="form-group">
                <label>Foto Utama Saat Ini:</label>
                <img id="current-image" src="" alt="Foto Produk Saat Ini">
                <small>Kosongkan input file di bawah jika tidak ingin mengganti foto.</small>
            </div>
            <div class="form-group">
                <label for="product_image">Ganti Foto Utama (Opsional):</label>
                <input type="file" id="product_image" name="product_image" accept="image/jpeg, image/png, image/webp">
                <small>Max 2MB. Tipe: JPG, PNG, WEBP.</small>
            </div>

            <div class="button-group">
                <button type="submit">Simpan Perubahan</button>
                <a href="/product_management.php">Batal</a>
            </div>
        </form>
    </div>

    <script src="https://cdn.quilljs.com/1.3.6/quill.min.js"></script>
</body>
</html>