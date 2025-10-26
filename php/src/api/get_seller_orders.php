<?php
// mock data
session_start();
$_SESSION['user_id']=21;
$_SESSION['role']='SELLER';

header('Content-Type: application/json');

// cek role
if ($_SESSION['role'] !== "SELLER"){
  http_response_code(403);
  echo json_encode(['success' => false, 'message' => 'Akses Ditolak']);
  exit;
}

$sellerUserId = $_SESSION['user_id'];
$orders=[];

// 1. konek ke db
$host = 'database'; $port = '5432'; $dbname = 'nimonspedia'; $user = 'user'; $password = 'password';
$dsn = "pgsql:host=$host;port=$port;dbname=$dbname;user=$user;password=$password";

try{
  $pdo =new PDO($dsn);
  $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

  // 2. dapetin store id seller yg lg login
  $stmt=$pdo->prepare('SELECT store_id FROM Store WHERE user_id = ?');
  $stmt->execute([$sellerUserId]);
  $storeId =$stmt->fetchColumn();

  // 3. ambil filter status dari param GET (jika ada)
  $statusFilter = isset($_GET['status']) ? $_GET['status'] : 'all';
  $validStatuses = ['waiting_approval', 'approved', 'rejected', 'on_delivery', 'received'];
  $sqlStatusCondition ='';
  $params=[$storeId]; // param ke-1 selalu store id

  if (in_array($statusFilter,$validStatuses )){
    $sqlStatusCondition = 'AND o.status = ?';
    $params[] = $statusFilter; // tambain status ke param, jika status valid
  }

  // 4. Query untuk ngambil data pesanan TOKO ini
  // jpin dengan user buat dapatin nama buyer
  $sql = "
    SELECT 
      o.order_id, o.created_at, o.total_price, o.status,
      u.name AS buyer_name, 
      oi.quantity, oi.price_at_order,
      p.product_name, p.main_image_path
      FROM \"Order\" o
      JOIN Users u ON o.buyer_id = u.user_id
      JOIN Order_Items oi ON o.order_id = oi.order_id
      JOIN Product p ON oi.product_id = p.product_id
      WHERE o.store_id = ?
      {$sqlStatusCondition}
      ORDER BY o.created_at DESC, o.order_id;
  ";

  $stmt = $pdo->prepare($sql);
  $stmt->execute($params);
  $results = $stmt->fetchAll(PDO::FETCH_ASSOC);

  // 5. kelompokin hasil query based on order_id (sama kek di order history)
  foreach ($results as $row){
    $orderId = $row['order_id'];
    if (!isset($orders[$orderId])){
      $orders[$orderId]= [
          'order_id' => $orderId,
          'created_at' => $row['created_at'],
          'total_price' => $row['total_price'],
          'status' => $row['status'],
          'buyer_name' => $row['buyer_name'],
          'items' => []
      ];
    }
    $orders[$orderId]['items'][]= [
          'product_name' => $row['product_name'],
          'quantity' => $row['quantity'],
          'price_at_order' => $row['price_at_order'],
          'main_image_path' => $row['main_image_path']
    ];
  }
  // kirim data sebagai json
  echo json_encode(array_values($orders));
} catch (Exception $e){
  http_response_code(500);
  echo json_encode(['success'=>false, 'message'=>'Gagal mengambil data pesanan' . $e->getMessage()]);
}
?>