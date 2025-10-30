<?php
session_start();
include '../api/get_store_details_info.php'; 

function slugify($string){
    $slug = strtolower($string);
    $slug = preg_replace('/[^a-z0-9]+/','_', $slug);
    $slug = trim($slug, '_');
    return $slug;
}

$products = $products ?? [];
if (count($products) > 0):
        foreach ($products as $product): 
        $storeSlug = slugify($product['store_name']);
        $productSlug = slugify($product['product_name']);
        ?>
            <a href="/<?= $storeSlug ?>/<?= $productSlug ?>?product_id=<?= $product['product_id'] ?>&&store_id=<?= $product['store_id'] ?>">
                <div>
                    <img src="<?= htmlspecialchars($product['main_image_path']) ?>" alt="product image" width="150">
                    <h3><?= htmlspecialchars($product['product_name']) ?></h3>
                    <p>Rp<?= number_format($product['price'], 0, ',', '.') ?></p>
                    <p><?= htmlspecialchars($product['store_name']) ?></p>
                </div>
            </a>
        <?php endforeach; ?>
        <?php else: ?>
            <!-- empty state -->
            <h3>Tidak ada produk yang ditemukan!</h3>
        <?php endif; ?>

<input type="hidden" id="totalPages" value="<?= $totalPages ?>">
<input type="hidden" id="currentPage" value="<?= $page ?>">
<input type="hidden" id="categoriesJSON" value="<?= htmlspecialchars(json_encode($categories)) ?>">