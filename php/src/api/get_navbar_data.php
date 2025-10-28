<?php
$id = $_SESSION['user_id'] ?? null;
$cartCount = 0;
$balance = 0;

if($id){
    $host = 'database';
    $port = '5432';
    $dbname = 'nimonspedia';
    $user = 'user';
    $password = 'password';
    $dsn = "pgsql:host=$host;port=$port;dbname=$dbname;user=$user;password=$password";

    try {
        $pdo = new PDO($dsn);
        $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    
        $cartSql = 'select count(cart_item_id) from cart_item where buyer_id = ?';
        $cartStmt = $pdo->prepare($cartSql);
        $cartStmt->execute([$id]);
        $cartCount = $cartStmt->fetchColumn();

        $balanceSql = 'select balance from users where user_id = ?';
        $balanceStmt = $pdo->prepare($balanceSql);
        $balanceStmt->execute([$id]);
        $balance = $balanceStmt->fetchColumn();
    } catch (Exception $e) {
        $errorMessage = $e->getMessage();
    }
}
?>

