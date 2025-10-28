<?php
session_start();
include '../api/get_discovery_product.php'; 

if (count($products) > 0):
        foreach ($products as $product): ?>
            <div>
                <img src="<?= htmlspecialchars($product['main_image_path']) ?>" alt="product image" width="150">
                <h3><?= htmlspecialchars($product['product_name']) ?></h3>
                <p>Rp<?= number_format($product['price'], 0, ',', '.') ?></p>
                <p><?= htmlspecialchars($product['store_name']) ?></p>
            </div>
        <?php endforeach; ?>
        <?php else: ?>
            <!-- empty state -->
            <h3>Tidak ada produk yang ditemukan!</h3>
        <?php endif; ?>

<input type="hidden" id="totalPages" value="<?= $totalPages ?>">
<input type="hidden" id="currentPage" value="<?= $page ?>">