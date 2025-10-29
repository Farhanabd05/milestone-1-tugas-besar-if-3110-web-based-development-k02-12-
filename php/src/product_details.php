<?php
session_start();
if (!isset($_SESSION['user_id']) || $_SESSION['role'] !== 'BUYER') {
    header('Location: /login.php');
    exit;
}

$uri = $_SERVER['REQUEST_URI'];
$uriPath = parse_url($uri, PHP_URL_PATH);
$parts = explode('/', trim($uriPath, '/'));

$storeSlug = $parts[0] ?? null;
$productSlug = $parts[1] ?? null;

$storeId = $_GET['store_id'] ?? null;
$productId = $_GET['product_id'] ?? null;

if(!$storeId || !$productId || !$storeSlug || !$productSlug){
    header("Location: /discovery.php");
    exit;
}

include 'api/get_navbar_data.php'; 
include 'component/navbar.php'; 
?>

<!DOCTYPE HTML>
<html lang="id">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Product Details</title>
    </head>
    <body>
        <h3>WONDERHOY</h3>
        <div id="product-details">
            <!-- dihandle js -->
        </div>

    <!-- TODO: -->
    <!-- Mekanisme add to cart -->
    <!-- toast notification after adding to cart -->
    <script src="/public/product_details.js"></script>
    </body>
</html>

