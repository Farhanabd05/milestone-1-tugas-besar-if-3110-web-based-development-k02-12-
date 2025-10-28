<?php
$id = $_SESSION['user_id'] ?? null;
$cardsPerPage = $_SESSION['cardsPerPage'] ?? 8;
$page = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1; // menyatakan sekarang lagi di halaman ke berapa

$search = $_GET['search'] ?? '';

$min = $_GET['min'] ?? 0;
$max = $_GET['max'] ?? 100000000;
$offset = (($page-1) * $cardsPerPage);

// Validation
if(!is_numeric($min)) $min = 0;
if(!is_numeric($max)) $max = 100000000;
if(!is_numeric($page)) $page = 1;

$min = (int)$min;
$max = (int)$max;
$page = max(1, (int)$page);

if($min<0) $min = 0;
if($max<$min) $max = $min + 1;
if($max>999999999) $max = 999999999;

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
    $page = min($page, $totalPages);

    $stmt = $pdo->prepare('
        SELECT main_image_path, product_name, price, store_name 
        FROM product p JOIN store s ON p.store_id = s.store_id
        WHERE price BETWEEN ? AND ?
        AND p.product_name ILIKE ?
        LIMIT ? OFFSET ?
    ');
    $stmt->execute([$min, $max, "%$search%", $cardsPerPage, $offset]);
    $products = $stmt->fetchAll(PDO::FETCH_ASSOC);
} catch (Exception $e) {
    $errorMessage = $e->getMessage();
}
?>

