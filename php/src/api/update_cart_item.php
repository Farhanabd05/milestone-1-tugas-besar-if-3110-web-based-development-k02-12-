<?php
session_start();

$_SESSION['user_id'] = 15;
$_SESSION['role'] = 'buyer';

// parse the data
$input = json_decode(file_get_contents('php://input'), true);
$productId = $input['product_id'] ?? null;
$quantity = $input['quantity'] ?? null;
$buyerId = $_SESSION['user_id'];



$host = 'database';
$port = '5432';
$dbname = 'nimonspedia';
$user = 'user';
$password = 'password';
$dsn = "pgsql:host=$host;port=$port;dbname=$dbname;user=$user;password=$password";

try {
    $pdo = new PDO($dsn);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

    $checkStmt = $pdo->prepare("
        SELECT cart_item_id 
        FROM cart_item
        WHERE buyer_id = ? AND product_id = ?
    ");
    $checkStmt->execute([$buyerId, $productId]);
    $isExist = $checkStmt->fetch(PDO::FETCH_ASSOC);

    if($quantity==0){
        $deleteStmt = $pdo->prepare("
        DELETE FROM cart_item
        WHERE buyer_id = ? AND product_id = ?
    ");
    $deleteStmt->execute([$buyerId, $productId]);
    } else if($isExist){
        $updateStmt = $pdo->prepare("
            UPDATE cart_item
            SET quantity = ?, updated_at = NOW()
            WHERE buyer_id = ? AND product_id = ?
        ");
        $updateStmt->execute([$quantity, $buyerId, $productId]);
    } else{
        $insertStmt = $pdo->prepare("
            INSERT INTO cart_item
            VALUES (?, ?, ?, NOW(), NOW())
        ");
        $insertStmt->execute([$buyerId, $productId, $quantity]);
    }
    echo json_encode(['success'=>true]);
} catch (Exception $e) {
    $errorMessage = $e->getMessage();
}
?>