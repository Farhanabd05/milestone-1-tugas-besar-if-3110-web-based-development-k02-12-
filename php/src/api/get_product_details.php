<?php
session_start();

header('Content-Type: application/json');
$sessionRole = $_SESSION['role'] ?? 'guest';
$buyerId = $_SESSION['user_id'] ?? null;

if(!$storeId || !is_numeric($storeId) || !$productId || !is_numeric($productId)){
    http_response_code(400);
    echo json_encode(['error'=>'Parameter store_id atau product_id tidak valid.']);
    exit;
}

$storeId=(int)$storeId;
$productId=(int)$productId;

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
        SELECT product_id, main_image_path, product_name, price, description, stock
        FROM product p
        WHERE s.store_id = ?
        AND product_id = ?
        AND p.deleted_at IS NULL
    ");
    $stmt->execute([$storeId, $productId]);
    $product = $stmt->fetch(PDO::FETCH_ASSOC);

    if(!$product){
        http_response_code(404); // Not Found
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
        SELECT DISTINCT c.category_id, c.name 
        FROM category NATURAL JOIN category_item
        WHERE product_id = ?
    ");
    $catStmt->execute([$productId]);
    $categories = $catStmt->fetchAll(PDO::FETCH_ASSOC);

    // store
    $storeStmt = $pdo->prepare("
        SELECT store_id, store_name, store_description
        FROM store
        WHERE store_id = ?
    ");
    $storeStmt->execute([$storeId]);
    $store = $storeStmt->fetch(PDO::FETCH_ASSOC);

    if(!$store){
        http_response_code(404);
        echo json_encode(['error'=>'Toko tidak ditemukan!']);
        exit;
    }
    // ambil cart hanya jika buyer login
    $cart = ['quantity' => 0]; // deafault utk guest
    if ($sessionRole==='BUYER' && $buyerid){
        $cartStmt = $pdo->prepare("
            SELECT quantity
            FROM cart_item
            WHERE buyer_id = ?
            AND product_id = ?
        ");
        $cartStmt->execute(([$buyerId,$productId]));
        $cartRes = $cartStmt->fetch(PDO::FETCH_ASSOC);
        if ($cartRes){
            $cart['quantity'] = (int)$cartResult['quantity'];
        }
    }
    $cartStmt->execute([$_SESSION['user_id'], $productId]);
    $cart = $cartStmt->fetch(PDO::FETCH_ASSOC);

    echo json_encode([
        'session' => $sessionRole, //kirim guest atau buyer
        'product' => $product,
        'categories' => $categories,
        'store' => $store,
        'cart' => $cart
    ]);
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['error' => 'Gagal mengambil detail produk: ' . $e->getMessage()]);
}
?>