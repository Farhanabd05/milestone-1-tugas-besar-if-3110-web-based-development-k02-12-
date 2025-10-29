<?php
session_start();

$_SESSION['user_id'] = 15;
$_SESSION['role'] = 'buyer';

$storeId = $_GET['store_id'] ?? null;
$productId = $_GET['product_id'] ?? null;
if(!$storeId || !$productId){
    http_response_code(400);
    echo json_encode(['error'=>'missing parameters']);
    exit;
}

$host = 'database';
$port = '5432';
$dbname = 'nimonspedia';
$user = 'user';
$password = 'password';
$dsn = "pgsql:host=$host;port=$port;dbname=$dbname;user=$user;password=$password";

function slugify($string){
    $slug = strtolower($string);
    $slug = preg_replace('/[^a-z0-9]+/','_', $slug);
    $slug = trim($slug, '_');
    return $slug;
}

try {
    $pdo = new PDO($dsn);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

    // fetch product
    $stmt = $pdo->prepare("
        SELECT product_id, main_image_path, product_name, store_name, price, description, stock
        FROM product p JOIN store s ON p.store_id = s.store_id
        WHERE s.store_id = ?
        AND product_id = ?
    ");
    $stmt->execute([$storeId, $productId]);
    $product = $stmt->fetch(PDO::FETCH_ASSOC);

    if(!$product){
        http_response_code(400);
        echo json_encode(['error'=>'Produk tidak ditemukan!']);
        exit;
    }

    // // so that the url stays pretty
    // $queriedProductName = slugify($product['product_name']);
    // $queriedStoreName = slugify($product['store_name']);
    // if(!($productSlug === $queriedProductName  && $storeSlug === $queriedStoreName)){
    //     $storeSlug = $queriedStoreName;
    //     $productSlug = $queriedProductName;

    //     $correctUrl = "/$storeSlug/$productSlug?product_id=$productId&&store_id=$storeId";
    //     echo "<script>history.replaceState(null,'','$correctUrl')</script>";
    // }

    // product categories
    $catStmt = $pdo->prepare("
        SELECT DISTINCT name 
        FROM category NATURAL JOIN category_item
        WHERE product_id = ?
    ");
    $catStmt->execute([$productId]);
    $categories = $catStmt->fetchAll(PDO::FETCH_ASSOC);

    // store
    $storeStmt = $pdo->prepare("
        SELECT store_name, store_description
        FROM store
        WHERE store_id = ?
    ");
    $storeStmt->execute([$storeId]);
    $store = $storeStmt->fetch(PDO::FETCH_ASSOC);

    // cart
    $cartStmt = $pdo->prepare("
        SELECT quantity
        FROM cart_item
        WHERE buyer_id = ?
        AND product_id = ?
    ");
    $cartStmt->execute([$_SESSION['user_id'], $productId]);
    $cart = $cartStmt->fetch(PDO::FETCH_ASSOC);

    header('Content-Type: application/json');
    echo json_encode([
        'session' => $_SESSION['role'],
        'product' => $product,
        'categories' => $categories,
        'store' => $store,
        'cart' => $cart ?: ['quantity'=>0]
    ]);
} catch (Exception $e) {
    $errorMessage = $e->getMessage();
}
?>