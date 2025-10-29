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
?>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Riwayat Pesanan</title>
    <script src="/public/order_history.js" defer></script>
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
        .order-footer { background-color: #f9f9f9; padding: 15px; text-align: right; border-top: 1px solid #ccc; }
        .order-actions { padding: 15px; border-top: 1px solid #eee; text-align: right; }
        .order-actions button { margin-left: 10px; padding: 8px 15px; cursor: pointer; }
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
    <h1>Riwayat Pesanan Saya</h1>
    <a href="/checkout.php">Kembali ke Checkout (untuk tes)</a>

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
    <p id="loading-indicator">Memuat riwayat pesanan...</p>

    <div id="order-list">
    </div>

</body>
</html>
<?php
}
?>