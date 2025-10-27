<?php

session_start();
$_SESSION['user_id'] = 13;
$_SESSION['role'] = 'BUYER';

$buyerId = $_SESSION['user_id'];
$orders = []; 
$host = 'database';
$port = '5432';
$dbname = 'nimonspedia';
$user = 'user';
$password = 'password';
$dsn = "pgsql:host=$host;port=$port;dbname=$dbname;user=$user;password=$password";

try {
    $pdo = new PDO($dsn);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

    $sql = '
        SELECT
            o.order_id,
            o.created_at,
            o.delivery_time,
            o.total_price,
            o.status,
            s.store_name,
            oi.quantity,
            oi.price_at_order,
            p.product_name,
            p.main_image_path
        FROM "Order" o
        JOIN Store s ON o.store_id = s.store_id
        JOIN Order_Items oi ON o.order_id = oi.order_id
        JOIN Product p ON oi.product_id = p.product_id
        WHERE o.buyer_id = ?
        ORDER BY o.created_at DESC, o.order_id;
    ';
    
    $stmt = $pdo->prepare($sql);
    $stmt->execute([$buyerId]);
    $results = $stmt->fetchAll(PDO::FETCH_ASSOC);

    foreach ($results as $row) {
        $orderId = $row['order_id'];
        
        if (!isset($orders[$orderId])) {
            $orders[$orderId] = [
                'order_id' => $orderId,
                'created_at' => $row['created_at'],
                'total_price' => $row['total_price'],
                'status' => $row['status'],
                'store_name' => $row['store_name'],
                'delivery_time' => $row['delivery_time'],
                'items' => [] // Buat array kosong untuk menampung item-itemnya
            ];
        }
        
        $orders[$orderId]['items'][] = [
            'product_name' => $row['product_name'],
            'quantity' => $row['quantity'],
            'price_at_order' => $row['price_at_order'],
            'main_image_path' => $row['main_image_path']
        ];
    }

} catch (Exception $e) {
    $errorMessage = $e->getMessage();
}

?>

<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Riwayat Pesanan</title>
    <style>
        body { font-family: sans-serif; margin: 2em; }
        .order-card { 
            border: 1px solid #ccc; 
            border-radius: 8px; 
            margin-bottom: 20px; 
            overflow: hidden; /* Agar border-radius rapi */
        }
        .order-header { 
            background-color: #f4f4f4; 
            padding: 15px; 
            border-bottom: 1px solid #ccc;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .order-header span { font-size: 0.9em; color: #555; }
        .order-header h3 { margin: 0; }
        .order-body { padding: 15px; }
        .item { 
            display: flex; 
            align-items: center; 
            gap: 15px; 
            margin-bottom: 10px; 
            padding-bottom: 10px;
            border-bottom: 1px solid #eee;
        }
        .item:last-child { border-bottom: none; margin-bottom: 0; padding-bottom: 0; }
        .item img { 
            width: 60px; 
            height: 60px; 
            object-fit: cover; 
            border-radius: 4px;
        }
        .item-details { flex-grow: 1; }
        .item-details strong { display: block; }
        .item-price { font-weight: bold; }
        .order-footer {
            background-color: #f9f9f9;
            padding: 15px;
            text-align: right;
            border-top: 1px solid #ccc;
        }
        .status-badge {
            padding: 5px 10px;
            border-radius: 12px;
            font-size: 0.9em;
            font-weight: bold;
            color: white;
        }
        .status-waiting_approval { background-color: #ffc107; color: #333; }
        .status-approved { background-color: #007bff; }
        .status-rejected { background-color: #dc3545; }
        .status-received { background-color: #28a745; }
    </style>
</head>
<body>
    <h1>Riwayat Pesanan Saya</h1>
    <a href="/checkout.php">Kembali ke Checkout (untuk tes)</a>
    <hr>

    <?php if (isset($errorMessage)): ?>
        <p style="color: red;"><strong>Error:</strong> <?php echo htmlspecialchars($errorMessage); ?></p>
    
    <?php elseif (empty($orders)): ?>
        <p>Anda belum memiliki riwayat pesanan.</p>

    <?php else: ?>
        <?php foreach ($orders as $order): ?>
            <div class="order-card">
                <div class="order-header">
                    <div>
                        <h3>Pesanan #<?php echo htmlspecialchars($order['order_id']); ?></h3>
                        <span>Toko: <?php echo htmlspecialchars($order['store_name']); ?></span>
                    </div>
                    <div>
                        <span class="status-badge status-<?php echo htmlspecialchars($order['status']); ?>">
                            <?php echo htmlspecialchars(ucfirst(str_replace('_', ' ', $order['status']))); ?>
                        </span>
                        <br>
                        <span style="text-align: right; display: block; margin-top: 5px;">
                            <?php echo date('d M Y, H:i', strtotime($order['created_at'])); ?>
                        </span>
                    </div>
                </div>
                
                <div class="order-body">
                    <?php foreach ($order['items'] as $item): ?>
                        <div class="item">
                            <img src="<?php echo htmlspecialchars($item['main_image_path']); ?>" alt="<?php echo htmlspecialchars($item['product_name']); ?>">
                            <div class="item-details">
                                <strong><?php echo htmlspecialchars($item['product_name']); ?></strong>
                                <span><?php echo htmlspecialchars($item['quantity']); ?> barang x Rp <?php echo number_format($item['price_at_order'], 0, ',', '.'); ?></span>
                            </div>
                            <div class="item-price">
                                Rp <?php echo number_format($item['price_at_order'] * $item['quantity'], 0, ',', '.'); ?>
                            </div>
                        </div>
                    <?php endforeach; ?>
                </div>

                <div class="order-footer">
                    <strong>Total Pesanan: Rp <?php echo number_format($order['total_price'], 0, ',', '.'); ?></strong>
                </div>
                <?php
                // cek apakah status 'on_delivery' dan waktu sekarang >= waktu pengiriman
                $showConfirmButton = false;
                if($order['status']==='on_delivery' && !empty($order['delivery_time'])){
                    // bandingin timestamp
                    if(time() >= strtotime($order['delivery_time'])){
                        $showConfirmButton = true;
                    }
                }
                ?>
                <?php if ($showConfirmButton): ?>
                    <div class="order-actions" id="actions-<?php echo $order['order_id']; ?>"> 
                        <button 
                            type="button" 
                            onclick="confirmReceipt(<?php echo $order['order_id']; ?>)"
                        >
                            Konfirmasi Terima Barang
                        </button>
                    </div>
                <?php endif; ?>
            </div>
        <?php endforeach; ?>
    
    <?php endif; ?>
    <script>
        // Fungsi Placeholder (akan kita isi nanti)
        function confirmReceipt(orderId) {
            if (confirm(`Apakah Anda yakin ingin mengonfirmasi penerimaan pesanan #${orderId}?`)) {
                // cari elemen spesifik untuk order ini
                const cardElement=event.target.closest('.order-card');
                const confirmButton=event.target;
                const actionContainer=document.getElementById(`actions-${orderId}`);
                const statusBadge=cardElement ? cardElement.querySelector('.status-badge') : null;

                // disable tombol
                if(confirmButton){
                    confirmButton.disabled=true;
                    confirmButton.textContent='Konfirmasi...';
                }

                const xhr =new XMLHttpRequest();
                xhr.open('POST','/api/confirm_receipt.php', true);
                xhr.setRequestHeader('Content-Type', 'application/json');

                xhr.onload = function() {
                    let responseData=null;
                    try{
                        responseData = JSON.parse(xhr.responseText);
                    }catch(e) {alert('Format respons server tidak valid.'); enableButton(); return;}

                    if (xhr.status >= 200 && xhr.status < 300 && responseData.success) {
                        alert(responseData.message);

                        // update UI: Ubah badge dan hapus tombol
                        if (statusBadge) {
                            statusBadge.textContent = 'Received';
                            statusBadge.className = 'status-badge status-received'; // Tambahkan class CSS jika perlu
                        }
                        if (actionContainer) {
                            actionContainer.remove(); // apus seluruh div tombol
                        }

                    } else {
                        alert('Gagal konfirmasi: ' + (responseData.message || `Error ${xhr.status}`)); enableButton();
                    }
                };
                xhr.onerror= function(){
                    alert('Tidak dapat terhubung ke server.'); enableButton();
                }
                xhr.send(JSON.stringify({order_id : orderId}));

                function enableButton() {
                    if (confirmButton) {
                        confirmButton.disabled = false;
                        confirmButton.textContent = 'Konfirmasi Terima Barang';
                    }
                }
            }
        }
    </script>
</body>
</html>