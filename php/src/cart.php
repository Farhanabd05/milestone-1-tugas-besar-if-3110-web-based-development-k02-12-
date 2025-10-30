<?php
session_start();

if (!isset($_SESSION['user_id']) || $_SESSION['role'] !== 'BUYER') {
    header('Location: /login.php'); // arahin ke login jika bukan buyer
    exit;
}

include 'api/get_navbar_data.php'; 
include 'component/navbar.php'; 
?>

<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Keranjang Belanja</title>
    <script src="/public/cart.js" defer></script>

    <style>
        body { font-family: sans-serif; margin: 2em; }
        .cart-container { display: flex; gap: 20px; }
        .cart-items { flex: 3; }
        .cart-summary { flex: 1; border: 1px solid #ccc; padding: 15px; border-radius: 8px; height: fit-content; }
        .store-group { margin-bottom: 20px; }
        .item-card { display: flex; gap: 15px; border-bottom: 1px solid #eee; padding: 10px 0; }
        .item-card img { width: 80px; height: 80px; object-fit: cover; }
        .item-info { flex: 1; }
        .item-actions { text-align: right; }
        .item-actions input { width: 50px; text-align: center; }
        .item-actions button { background-color: #dc3545; color: white; border: none; cursor: pointer; padding: 5px; }
        #loading-cart { font-style: italic; color: #888; text-align: center; }
        #cart-items-container:empty::after { content: "Keranjang Anda kosong."; color: #888; }
        #checkout-btn { width: 100%; padding: 10px; font-size: 1.1em; background-color: #28a745; color: white; border: none; cursor: pointer; border-radius: 5px; }
        #checkout-btn:disabled { background-color: #ccc; }
    </style>
</head>
<body>

    <h1>Keranjang Belanja Anda</h1>

    <div class="cart-container">
        <div class="cart-items" id="cart-items-container">
            <p id="loading-cart">Memuat keranjang...</p>
        </div>

        <div class="cart-summary" id="cart-summary-container">
            </div>
    </div>

</body>
</html>