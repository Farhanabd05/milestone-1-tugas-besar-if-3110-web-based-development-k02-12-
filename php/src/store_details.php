<?php 
session_start();
$_SESSION['user_id'] = 15;
$_SESSION['role'] = 'buyer';

$storeId = $_GET["store_id"] ?? null;
if(!$storeId || !is_numeric($storeId)){
    header("Location: /discovery.php");
    exit;
}

// trik mengatasi form resubmission
if($_SERVER['REQUEST_METHOD'] === 'POST'){
    if(isset($_POST['cardsPerPage'])){
        $_SESSION['cardsPerPage'] = $_POST['cardsPerPage'];
    }
    header("Location: ". $_SERVER['PHP_SELF'] . "?" . $_SERVER['QUERY_STRING']);
    exit;
}
$cardsPerPage = $_SESSION['cardsPerPage'] ?? 8;

include 'api/get_navbar_data.php'; 
include 'component/navbar.php'; 
include 'api/get_store_details_info.php'; 
?>

<!DOCTYPE HTML>
<html lang="id">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Product Discovery</title>
    </head>
    <body>
    <div id="storeInfo">
        <!-- di-handle oleh js -->
    </div>
    <hr>
    <!-- Filter, form hanlding -->
    <form method="get" id="searchForm">
        <!-- product name search -->
        <input
        type="text"
        name="search"
        id="searchInput"
        placeholder="Cari produk..."
        value="<?= htmlspecialchars($_GET['search'] ?? '')?>"
        autocomplete="off"
        >

        <!-- price range -->
        <label>Min Price:
            <input type="number" name="min" placeholder="0" min=0>
        </label>
        <label>Max Price:
            <input type="number" name="max" placeholder="100000000" max=999999999>
        </label>

        <!-- categorical search -->
        <fieldset id="categoryFieldset">
            <legend>Kategori</legend>
            <!-- di-handle oleh js -->
        </fieldset>
        <br>
        <button type="submit">Filter</button>
    </form>

    <!-- cardsPerPage button -->
    <div id="cardsPerPageButtons">
        <button name="cardsPerPage" value=4>4</button>
        <button name="cardsPerPage" value=8>8</button>
        <button name="cardsPerPage" value=12>12</button>
        <button name="cardsPerPage" value=20>20</button>
    </div>

    <!-- TODO: delete this. For validation only -->
    <h3 id="cardsPerPageDisplay" type="hidden"><?= $cardsPerPage ?></h3>

    <!-- cards -->
    <!-- TODO: waktu styling, bedain yang stok = 0. Dont do inline CSS! Below is temporary -->
    <!-- TODO: make sure skeleton works -->
    <div id="product-grid" style="display:grid; grid-template-columns: repeat(4, 1fr)">
        <!-- di-handle oleh js -->
    </div>

    <!-- pagination -->
    <form id="paginationForm" method="get">
        <a id="prevPageBtn" class="page-link" href="#">Prev</a>
        <h3 id="paginationText"></h3>
        <a id="nextPageBtn" class="page-link" href="#">Next</a>
    </form>

    <hr>
    <!-- TODO: delete this -->
    <h3>End of Page</h3>
<script src="public/store_details.js"></script>
</body>
</html>