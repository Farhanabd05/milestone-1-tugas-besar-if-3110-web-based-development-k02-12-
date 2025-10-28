<?php
$id = $_SESSION['user_id'] ?? null;
$cardsPerPage = $_SESSION['cardsPerPage'] ?? 8;
$page = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
$min = $_GET['min'] ?? 0;
$max = $_GET['max'] ?? 100000000;
$offset = (($page-1) * $cardsPerPage) % $cardsPerPage;

$host = 'database';
$port = '5432';
$dbname = 'nimonspedia';
$user = 'user';
$password = 'password';
$dsn = "pgsql:host=$host;port=$port;dbname=$dbname;user=$user;password=$password";

try {
    $pdo = new PDO($dsn);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

    $countStmt = $pdo->prepare('SELECT COUNT(*) FROM product WHERE price BETWEEN ? AND ?');
    $countStmt->execute([$min, $max]);
    $totalProducts = $countStmt->fetchColumn();
    $totalPages = ceil($totalProducts/$cardsPerPage);

    $stmt = $pdo->prepare('
        SELECT main_image_path, product_name, price, store_name 
        FROM product p JOIN store s ON p.store_id = s.store_id
        WHERE price BETWEEN ? AND ?
        LIMIT ? OFFSET ?
    ');
    $stmt->execute([$min, $max, $cardsPerPage, $offset]);
    $products = $stmt->fetchAll(PDO::FETCH_ASSOC);
} catch (Exception $e) {
    $errorMessage = $e->getMessage();
}
?>

