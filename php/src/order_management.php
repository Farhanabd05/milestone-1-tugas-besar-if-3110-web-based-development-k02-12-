<?php
// /order_management.php

// MULAI MOCK SESI (Pura-pura Login sebagai Seller ID 21)
// Seller ID 21 memiliki Store ID 1 (PD Puspita Natsir) di init.sql
session_start();
$_SESSION['user_id'] = 21; // Pastikan ini ID Seller dari init.sql Anda
$_SESSION['role'] = 'SELLER';
// AKHIR MOCK SESI

// Periksa apakah pengguna adalah Seller
if ($_SESSION['role'] !== 'SELLER') {
    // Redirect ke halaman login atau halaman lain jika bukan seller
    header('Location: /login.php'); // Ganti '/login.php' jika perlu
    exit;
}

?>

<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manajemen Pesanan</title>
    <script src="/public/order_management.js" defer></script>
    
    <style>
        body { font-family: sans-serif; margin: 2em; }
        .filter-container { margin-bottom: 20px; }
        .order-card { border: 1px solid #ccc; border-radius: 8px; margin-bottom: 20px; overflow: hidden; }
        .order-header { background-color: #f4f4f4; padding: 15px; border-bottom: 1px solid #ccc; display: flex; justify-content: space-between; align-items: center; }
        .order-header span { font-size: 0.9em; color: #555; }
        .order-header h3 { margin: 0; }
        .order-body { padding: 15px; }
        .item { display: flex; align-items: center; gap: 15px; margin-bottom: 10px; padding-bottom: 10px; border-bottom: 1px solid #eee; }
        .item:last-child { border-bottom: none; margin-bottom: 0; padding-bottom: 0; }
        .item img { width: 60px; height: 60px; object-fit: cover; border-radius: 4px; }
        .item-details { flex-grow: 1; }
        .item-details strong { display: block; }
        .item-price { font-weight: bold; }
        .order-actions { padding: 15px; border-top: 1px solid #eee; text-align: right; }
        .order-actions button { margin-left: 10px; padding: 8px 15px; cursor: pointer; }
        .order-footer { background-color: #f9f9f9; padding: 15px; text-align: right; border-top: 1px solid #ccc; }
        .status-badge { padding: 5px 10px; border-radius: 12px; font-size: 0.9em; font-weight: bold; color: white; }
        .status-waiting_approval { background-color: #ffc107; color: #333; }
        .status-approved { background-color: #007bff; }
        .status-on_delivery { background-color: #17a2b8; }
        .status-received { background-color: #28a745; }
        .status-rejected { background-color: #dc3545; }
        #loading-indicator { font-style: italic; color: #888; }
        #order-list:empty::after { content: "Tidak ada pesanan untuk ditampilkan."; color: #888; display: block; margin-top: 20px; text-align: center; }
    </style>
</head>
<body>
    <h1>Manajemen Pesanan Toko Anda</h1>

    <div class="filter-container">
        <label for="status-filter">Filter Status:</label>
        <select id="status-filter">
            <option value="all">Semua</option>
            <option value="waiting_approval">Menunggu Persetujuan</option>
            <option value="approved">Disetujui</option>
            <option value="on_delivery">Dalam Pengiriman</option>
            <option value="received">Diterima</option>
            <option value="rejected">Ditolak</option>
        </select>
        </div>

    <hr>

    <div id="order-list">
        <p id="loading-indicator">Memuat pesanan...</p>
        </div>

</body>
</html>