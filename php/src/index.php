<?php
// untuk product_details.php
session_start();
$uri = $_SERVER['REQUEST_URI'];
$uriPath = parse_url($uri, PHP_URL_PATH);
$parts = explode('/', trim($uriPath, '/'));

$storeSlug = $parts[0] ?? null;
$productSlug = $parts[1] ?? null;

$storeId = $_GET['store_id'] ?? null;
$productId = $_GET['product_id'] ?? null;

if(preg_match('/\.(?:js)$/', $uriPath)){
    return false;
}

if($storeSlug && $productSlug && $storeId && $productId){
    include 'product_details.php';
    exit;
}


// echo 'Hello World dari PHP!';

$host = 'database';       
$port = '5432';
$dbname = 'nimonspedia';
$user = 'user';
$password = 'password';

$dsn = "pgsql:host=$host;port=$port;dbname=$dbname;user=$user;password=$password";

try {
    $pdo = new PDO($dsn);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

    // echo '<br>Koneksi ke database SUKSES!';

    $stmt = $pdo->query('SELECT name FROM Category');
    
    // echo '<h3>Kategori Produk (dari DB):</h3>';
    // echo '<ul>';
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        // echo '<li>' . htmlspecialchars($row['name']) . '</li>';
    }
    // echo '</ul>';

} catch (PDOException $e) {
    // echo '<br><strong style="color: red;">Koneksi ke database GAGAL:</strong> ' . $e->getMessage();
}

// echo '<script src="/public/index.js"></script>';

?>

<!DOCTYPE HTML>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="/style/notfound.css">
    
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:ital,opsz,wght@0,14..32,100..900;1,14..32,100..900&family=Montserrat:ital,wght@0,100..900;1,100..900&family=Roboto:ital,wght@0,100..900;1,100..900&display=swap" rel="stylesheet">

    <title>Page Not Found</title>
</head>
<body>
    <div class="notfound">Whoops. It seems that this page is unavailable. <a href="/discovery.php">Go back to homepage</a></div>
</body>