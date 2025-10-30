<?php
session_start();

if ($_SESSION['role'] !== 'SELLER') {
    header('Location: /login.php'); // arahin ke login jika bukan seller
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
    <title>Dashboard Seller</title>
    <script src="/public/dashboard.js" defer></script>

    <style>
        body { font-family: sans-serif; margin: 2em; background-color: #f8f9fa; }
        .dashboard-container { max-width: 900px; margin: auto; background-color: #fff; padding: 20px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .store-info { border-bottom: 1px solid #eee; padding-bottom: 15px; margin-bottom: 20px; }
        .stats-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 15px; margin-bottom: 25px; }
        .stat-card { border: 1px solid #ddd; border-radius: 5px; padding: 15px; text-align: center; background-color: #f9f9f9; }
        .stat-card h3 { margin-top: 0; margin-bottom: 5px; font-size: 1.1em; color: #555; }
        .stat-card .value { font-size: 1.8em; font-weight: bold; color: #333; }
        .actions-container { display: flex; gap: 10px; flex-wrap: wrap; }
        .actions-container button { padding: 10px 15px; font-size: 1em; cursor: pointer; background-color: #007bff; color: white; border: none; border-radius: 5px; }
        .actions-container button:hover { background-color: #0056b3; }
        #loading-stats { color: #888; font-style: italic; }
    </style>
</head>
<body>

    <div class="dashboard-container">
        <h1>Dashboard Toko</h1>

        <div class="store-info" id="store-info-section">
            <h2>Informasi Toko</h2>
            <p id="loading-store">Memuat info toko...</p>
            </div>

        <h2>Statistik Cepat</h2>
        <div class="stats-grid" id="stats-grid-section">
            <p id="loading-stats">Memuat statistik...</p>
            </div>

        <h2>Aksi Cepat</h2>
        <div class="actions-container">
            <button id="manage-products-btn">Kelola Produk</button>
            <button id="view-orders-btn">Lihat Orders</button>
            <button id="add-product-btn">Tambah Produk Baru</button>
        </div>
    </div>

</body>
</html>