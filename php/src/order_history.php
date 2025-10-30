<?php

session_start();
if (!isset($_SESSION['user_id']) || $_SESSION['role'] !== 'BUYER') {
    header('Location: /login.php');
    exit;
}

$isAjaxRequest = isset($_SERVER['HTTP_X_REQUESTED_WITH']) && strtolower($_SERVER['HTTP_X_REQUESTED_WITH']) === 'xmlhttprequest';

if ($isAjaxRequest) {
    header('Content-Type: application/json');
    
    $response = ['success' => false, 'orders' => [], 'message' => ''];
    
    // Cek role buyer
    if ($_SESSION['role'] !== 'BUYER') {
        http_response_code(403);
        $response['message'] = 'Akses ditolak.';
        echo json_encode($response);
        exit;
    }
    
    $buyerId = $_SESSION['user_id'];
    
    // Koneksi DB
    $host = 'database'; $port = '5432'; $dbname = 'nimonspedia'; $user = 'user'; $password = 'password';
    $dsn = "pgsql:host=$host;port=$port;dbname=$dbname;user=$user;password=$password";

    try {
        $pdo = new PDO($dsn);
        $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

        // Ambil filter status dari parameter GET
        $statusFilter = isset($_GET['status']) ? $_GET['status'] : 'all';
        $validStatuses = ['waiting_approval', 'approved', 'rejected', 'on_delivery', 'received'];
        
        $sqlWhereStatus = '';
        $params = [$buyerId];

        if (in_array($statusFilter, $validStatuses)) {
            $sqlWhereStatus = 'AND o.status = ?';
            $params[] = $statusFilter;
        }

        $sql = "
            SELECT
                o.order_id, o.created_at, o.total_price, o.status, o.delivery_time,
                o.shipping_address, o.reject_reason,
                s.store_name,
                oi.quantity, oi.price_at_order,
                p.product_name, p.main_image_path
            FROM \"Order\" o
            JOIN Store s ON o.store_id = s.store_id
            JOIN Order_Items oi ON o.order_id = oi.order_id
            JOIN Product p ON oi.product_id = p.product_id
            WHERE o.buyer_id = ? {$sqlWhereStatus}
            ORDER BY o.created_at DESC, o.order_id;
        ";
        
        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);
        $results = $stmt->fetchAll(PDO::FETCH_ASSOC);

        $orders = [];
        foreach ($results as $row) {
            $orderId = $row['order_id'];
            if (!isset($orders[$orderId])) {
                $orders[$orderId] = [
                    'order_id' => $orderId,
                    'created_at' => $row['created_at'],
                    'total_price' => $row['total_price'],
                    'status' => $row['status'],
                    'delivery_time' => $row['delivery_time'],
                    'shipping_address' => $row['shipping_address'], 
                    'reject_reason' => $row['reject_reason'],    
                    'store_name' => $row['store_name'],
                    'items' => []
                ];
            }
            $orders[$orderId]['items'][] = [
                'product_name' => $row['product_name'],
                'quantity' => $row['quantity'],
                'price_at_order' => $row['price_at_order'],
                'main_image_path' => $row['main_image_path']
            ];
        }
        
        $response['success'] = true;
        $response['orders'] = array_values($orders);

    } catch (Exception $e) {
        http_response_code(500);
        $response['message'] = 'Gagal mengambil data riwayat: ' . $e->getMessage();
    }
    
    echo json_encode($response);
    exit;

} else {
    // === BAGIAN UNTUK AKSES BROWSER NORMAL ===
include 'api/get_navbar_data.php'; 
include 'component/navbar.php'; 
?>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Riwayat Pesanan</title>
    <script src="/public/order_history.js" defer></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/style/order_history.css">
</head>
<body>
    <div class="history-container">
        <div class="history-header">
            <h1>Riwayat Pesanan</h1>
        </div>

    <div class="filter-container">
        <label for="status-filter">Filter Status:</label>
        <select id="status-filter">
            <option value="all">Semua Pesanan</option>
            <option value="waiting_approval">Menunggu Persetujuan</option>
            <option value="approved">Disetujui</option>
            <option value="on_delivery">Dalam Pengiriman</option>
            <option value="received">Diterima</option>
            <option value="rejected">Ditolak</option>
        </select>
    </div>
        <p id="loading-indicator">Memuat riwayat pesanan...</p>

        <div id="order-list">
        </div>

</body>
</html>
<?php
}
?>