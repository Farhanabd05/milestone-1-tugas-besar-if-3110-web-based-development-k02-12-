<?php 
session_start();
$_SESSION['user_id'] = 15;
$_SESSION['role'] = 'buyer';

// range harga
$min = $_GET['min'] ?? 0;
$max = $_GET['max'] ?? 100000000;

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
include 'api/get_discovery_product.php'; 
?>

<!DOCTYPE HTML>
<html lang="id">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Product Discovery</title>
    </head>
    <body>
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
            <input type="number" name="min" placeholder="<?= htmlspecialchars($min)?>">
        </label>
        <label>Max Price:
            <input type="number" name="max" placeholder="<?= htmlspecialchars($max)?>">
        </label>

        <!-- categorical search -->
        <fieldset>
            <legend>Kategori</legend>
            <?php foreach ($categories as $cat): ?>
                <?php $isChecked = in_array($cat['category_id'], $_GET['categories'] ?? []); ?>
                <label>
                    <input
                        type="checkbox"
                        name="categories[]"
                        value="<?= htmlspecialchars($cat['category_id']) ?>"
                        <?= $isChecked ? 'checked' : '' ?>
                    >
                    <?= htmlspecialchars($cat['name']) ?>
                </label>
            <?php endforeach; ?>
        </fieldset>
        <br>
        <button type="submit">Filter</button>
    </form>

    <div id="cardsPerPageButtons">
        <?php foreach ([4,8,12,20] as $num): ?>
            <button name="cardsPerPage" value=<?= $num ?>><?= $num ?></button>
        <?php endforeach; ?>
    </div>

    <h3 id="cardsPerPageDisplay" type="hidden"><?= $cardsPerPage ?></h3>

    <!-- cards -->
    <!-- TODO: waktu styling, bedain yang stok = 0. Dont do inline CSS! Below is temporary -->
    <!-- TODO: make sure skeleton works -->
    <div id="product-grid" style="display:grid; grid-template-columns: repeat(4, 1fr)">
        <?php for($i=0; $i<20;$i++): ?>
            <div class="skeleton-card">SKELETON PLACEHOLDER</div>
        <?php endfor; ?>
    </div>

    <!-- pagination -->
    <form method="get">
        <!-- hidden input -->
        <input type="hidden" name="search" value="<?= htmlspecialchars($_GET['search'] ?? '') ?>">
        <input type="hidden" name="min" value="<?= htmlspecialchars($min) ?>">
        <input type="hidden" name="max" value="<?= htmlspecialchars($max) ?>">
        <?php 
            $selectedCategories = $_GET['categories'] ?? [];
            foreach ($selectedCategories as $selCat):
        ?>
        <input type="hidden" name="categories[]" value="<?= htmlspecialchars($selCat) ?>">
        <?php endforeach; ?>

        <a id="prevPageBtn" class="page-link" href="?<?= http_build_query(array_merge($_GET, ['page'=>$page-1])) ?>">Prev</a>
        <h3>
            Page 
            <input
            type="number"
            name="page"
            min="1"
            max="<?= htmlspecialchars($totalPages)?>"
            value="<?= htmlspecialchars($page)?>"
            >
            of  
            <?= htmlspecialchars($totalPages) ?> 
        </h3>
            <a id="nextPageBtn" class="page-link" href="?<?= http_build_query(array_merge($_GET, ['page'=>$page+1])) ?>">Next</a>
    </form>

    <hr>
    <h3>End of Page</h3>
<script src="public/discovery.js"></script>
</body>
</html>