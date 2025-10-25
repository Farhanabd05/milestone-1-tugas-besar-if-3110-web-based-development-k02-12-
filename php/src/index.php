<?php

echo 'Hello World dari PHP!';

$host = 'database';       
$port = '5432';
$dbname = 'nimonspedia';
$user = 'user';
$password = 'password';

$dsn = "pgsql:host=$host;port=$port;dbname=$dbname;user=$user;password=$password";

try {
    $pdo = new PDO($dsn);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

    echo '<br>Koneksi ke database SUKSES!';

    $stmt = $pdo->query('SELECT name FROM Category');
    
    echo '<h3>Kategori Produk (dari DB):</h3>';
    echo '<ul>';
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        echo '<li>' . htmlspecialchars($row['name']) . '</li>';
    }
    echo '</ul>';

} catch (PDOException $e) {
    echo '<br><strong style="color: red;">Koneksi ke database GAGAL:</strong> ' . $e->getMessage();
}

echo '<script src="/public/index.js"></script>';

?>