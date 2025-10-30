<?php

$uri = $_SERVER['REQUEST_URI'];
$uriPath = parse_url($uri, PHP_URL_PATH);
$parts = explode('/', trim($uriPath, '/'));

$storeSlug = $parts[0] ?? null;
$productSlug = $parts[1] ?? null;

$storeId = $_GET['store_id'] ?? null;
$productId = $_GET['product_id'] ?? null;

if(!$storeId || !$productId || !$storeSlug || !$productSlug){
    header("Location: /discovery.php");
    exit;
}

include 'api/get_navbar_data.php'; 
include 'component/navbar.php'; 
?>

<!DOCTYPE HTML>
<html lang="id">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Product Details</title>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
        <style>
            * { margin: 0; padding: 0; box-sizing: border-box; }
            body { 
                font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif; 
                background: #f7f7f7; 
                color: #212121;
                line-height: 1.5;
            }
            .container { 
                max-width: 1200px; 
                margin: 0 auto; 
                padding: 24px 16px; 
            }
            #product-details { 
                background: white; 
                border-radius: 8px; 
                overflow: hidden;
            }
            .product-grid { 
                display: grid; 
                grid-template-columns: 480px 1fr; 
                gap: 0; 
            }

            .image-section {
                padding: 24px;
                background: #fafafa;
                border-right: 1px solid #e5e5e5;
            }
            .product-image { 
                width: 100%;
                height: 480px;
                border-radius: 8px; 
                object-fit: contain;
                background: white;
                border: 1px solid #e5e5e5;
             }
            .product-info { 
                padding: 24px 32px; 
            }
             .product-info h1 { 
                font-size: 24px;
                font-weight: 600;
                margin-bottom: 8px; 
                color: #212121;
                line-height: 1.3;
             }
            .store-name {
                color: #6d7588; 
                font-size: 14px;
                margin-bottom: 20px;
                display: flex;
                align-items: center;
                gap: 8px;
            }
            .store-name a {
                color: #00AA5B;
                text-decoration: none;
                font-weight: 500;
            }
            .store-name a:hover {
                text-decoration: underline;
             }
            .price { 
                font-size: 32px; 
                color: #212121; 
                 font-weight: bold; 
                margin: 16px 0; 
             }
             .stock { 
                color: #6d7588; 
                font-size: 14px;
                margin-bottom: 20px;
            }
            .stock span {
                color: #212121;
                font-weight: 500;
             }
            .description { 
                 line-height: 1.6; 
                color: #6d7588; 
                font-size: 14px;
                margin: 20px 0;
                padding: 16px;
                background: #f7f7f7;
                border-radius: 8px;
             }
             .categories { 
                 display: flex; 
                gap: 8px; 
                 flex-wrap: wrap; 
                margin: 20px 0; 
             }
             .category-tag { 
                background: #f0f0f0; 
                color: #6d7588; 
                padding: 6px 12px; 
                border-radius: 6px; 
                font-size: 13px;
                font-weight: 500;
             }            
             .quantity-control { 
                 display: flex; 
                 align-items: center; 
                gap: 0; 
                margin: 24px 0;
                width: fit-content;
                border: 1px solid #e5e5e5;
                border-radius: 8px;
                overflow: hidden;
             }
             .quantity-control button { 
                width: 36px; 
                height: 36px; 
                border: none;
                 background: white; 
                color: #00AA5B; 
                font-size: 20px; 
                font-weight: 600;
                 cursor: pointer; 
                 transition: all 0.3s;
                 display: flex;
                 align-items: center;
                 justify-content: center;
             }
             .quantity-control button:hover { 
                background: #f7f7f7; 
             }
             .quantity-control button:active {
                background: #e5e5e5;
            }
            .quantity-control button:disabled {
                color: #bbb;
                cursor: not-allowed;
                background: white;
             }
             .quantity-control input { 
                width: 60px; 
                height: 36px;
                 text-align: center; 
                font-size: 14px; 
                 font-weight: 600;
                border: none;
                border-left: 1px solid #e5e5e5;
                border-right: 1px solid #e5e5e5;
                outline: none;
             }
            
             .cart-actions {
                display: flex;
                gap: 12px;
                margin-top: 24px;
             }
             .btn-add-cart, .btn-view-cart { 
                 flex: 1;
                 border: none; 
                padding: 12px 24px; 
                font-size: 14px; 
                 font-weight: 600;
                 border-radius: 8px; 
                 cursor: pointer; 
                transition: all 0.2s;
                font-family: inherit;
             }
            .btn-add-cart {
                background: #00AA5B;
                color: white;
             }
            .btn-add-cart:hover {
                background: #008d4c;
             }
            .btn-add-cart:disabled {
                background: #e5e5e5;
                color: #bbb;
                cursor: not-allowed;
            }
             .btn-view-cart {
                background: white;
                color: #00AA5B;
                border: 1px solid #00AA5B;
             }
             .btn-view-cart:hover {
                background: #f0fdf7;
             }
            
            @media (max-width: 768px) { 
                .product-grid { grid-template-columns: 1fr; }
                .cart-actions { flex-direction: column; }
            }

            .store-info {
                margin-top: 32px;
                padding-top: 24px;
                border-top: 1px solid #e5e5e5;
            }
            .store-info h3 {
                font-size: 16px;
                font-weight: 600;
                margin-bottom: 12px;
                color: #212121;
            }
            .store-info p {
                font-size: 14px;
                color: #6d7588;
                line-height: 1.6;
            }
            .store-info a {
                color: #00AA5B;
                text-decoration: none;
                font-weight: 600;
            }
            .store-info a:hover {
                text-decoration: underline;
            }
            /* Loading Skeleton */
           .skeleton-card {
                padding: 60px;
                text-align: center;
                color: #6d7588;
                font-size: 14px;
            }
            
            /* Login Prompt */
            .login-prompt {
                padding: 16px;
                background: #fff8e6;
                border: 1px solid #ffe699;
                border-radius: 8px;
                text-align: center;
                margin-top: 24px;
                font-size: 14px;
                color: #6d7588;
            }
            .login-prompt a {
                color: #00AA5B;
                font-weight: 600;
                text-decoration: none;
            }
            .login-prompt a:hover {
                text-decoration: underline;
            }

            @media (max-width: 768px) {
                .product-grid { 
                    grid-template-columns: 1fr; 
                }
                .image-section {
                    border-right: none;
                    border-bottom: 1px solid #e5e5e5;
                }
                .product-image {
                    height: 320px;
                }
                .product-info {
                    padding: 20px 16px;
                }
                .price {
                    font-size: 28px;
                }
             }
        </style>
    </head>
    <body>
        <div class="container">
            <div id="product-details">
                <!-- dihandle js -->
            </div>
        </div>

    <!-- TODO: -->
    <!-- Mekanisme add to cart -->
    <!-- toast notification after adding to cart -->
    <script src="/public/product_details.js"></script>
    </body>
</html>