<?php
// mock data
session_start();
if (!isset($_SESSION['user_id']) || $_SESSION['role'] !== 'BUYER') {
    header('Location: /login.php');
    exit;
}

include 'api/get_navbar_data.php'; 
include 'component/navbar.php'; 
?>

<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Checkout</title>
  <script src="/public/checkout.js" defer></script>
  <style>
      body { font-family: sans-serif; margin: 2em; }
      .store-group { margin-bottom: 20px; border: 1px solid #ccc; padding: 10px; border-radius: 5px; }
      .item { display: flex; align-items: center; gap: 10px; margin-bottom: 5px; }
      .item img { width: 50px; height: 50px; object-fit: cover; }
      #total-summary { font-size: 1.2em; font-weight: bold; margin-top: 20px; }
  </style>
</head>
<body>
<h2>Halaman Checkout</h2>
    <p>Mohon periksa kembali pesanan Anda sebelum melanjutkan.</p>

    <h3>Informasi Pembeli</h3>
    <div id="buyer-info">
        <p>
            <strong>Alamat Pengiriman:</strong> 
            <div id="shipping-address" contenteditable="false" style="border: 1px dashed transparent; padding: 5px; margin-top: 5px;">
                </div>
            <button id="edit-address-button" type="button" style="margin-top: 5px;">Ubah Alamat</button> 
        </p>
        <p><strong>Saldo Anda:</strong> <span id="buyer-balance">Rp 0</span></p> 
    </div>

    <h3>Ringkasan Pesanan</h3>
    <div id="order-summary">
        </div>

    <div id="total-summary">
        </div>
    
    <button id="checkout-button">Bayar Sekarang</button></body>
</html>