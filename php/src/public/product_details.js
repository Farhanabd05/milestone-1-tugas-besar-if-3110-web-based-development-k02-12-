function showSkeletons(){
    const container = document.getElementById("product-details");
    
    container.innerHTML = `
    <div class="skeleton-card">Now loading...</div>
    `;
    
}

function setupQuantityControls(stock, initQuantity){
    const input = document.getElementById("quantity-input");
    const incBtn = document.getElementById("inc-btn");
    const decBtn = document.getElementById("dec-btn");
    const addToCartBtn = document.getElementById("cart-btn");
    input.value = initQuantity || 0;
    const isOutOfStock = (stock === 0);
    if(isOutOfStock){
        input.disabled = true;
        incBtn.disabled = true;
        decBtn.disabled = true;
    }else{
        input.disabled = false;
        incBtn.disabled = false;
        decBtn.disabled = false;
    }
    if(addToCartBtn){
        addToCartBtn.disabled = isOutOfStock;
    }
    if (isOutOfStock && addToCartBtn){
        addToCartBtn.textContent = "Stok Habis";
    }
    function clamp(val){
        return Math.min(Math.max(val,0), stock);
    }
    function update(newVal){
        const clampedVal =clamp(newVal);
        input.value = clampedVal;
        if (decBtn) decBtn.disabled = (clampedVal <= 0 || (stock===0));
        if (incBtn) incBtn.disabled = (clampedVal >= stock || (stock===0));
    }

    incBtn.addEventListener("click", ()=>{
        const current = parseInt(input.value) || 0;
        update(current+1);
    });
    decBtn.addEventListener("click", ()=>{
        const current = parseInt(input.value) || 0;
        update(current-1);
    });
    input.addEventListener("input", ()=>{
        const val = parseInt(input.value);
        if (isNaN(val)) input.value=0;
        else update(val);
    });
    update(initQuantity || 0);
}

function updateNavbarCartCount(count) {
    const cartBadge = document.getElementById('cart-badge'); 
    if (cartBadge) {
        cartBadge.textContent = count;
        cartBadge.style.display = count > 0 ? 'inline-block' : 'none'; 
    }
}

document.addEventListener("DOMContentLoaded", ()=>{
    const params = new URLSearchParams(window.location.search);
    const storeId = params.get("store_id");
    const productId = params.get("product_id");

    // just in case validation on php didnt work
    if(!storeId||!productId){
        console.error("Store ID or Product ID missing");
        document.getElementById("product-details").innerHTML = '<h3>Parameter tidak valid.</h3>';
        window.location.href = "/discovery.php";
        return;
    }

    const container = document.getElementById("product-details");

    showSkeletons();
    const xhrLoad = new XMLHttpRequest();
    // console.log('store_id',storeId);
    // console.log('product_id', productId);
    const apiUrl = `/api/get_product_details.php?store_id=${storeId}&product_id=${productId}`;
    xhrLoad.open('GET', apiUrl, true);

    xhrLoad.onload = function() {
        if (xhrLoad.status >= 200 && xhrLoad.status < 300) {
            try {
                const data = JSON.parse(xhrLoad.responseText);

                // cek error
                if (data.error) {
                    container.innerHTML = `<h3>${data.error}</h3>`;
                    return;
                }

                const { session, product, categories, store, cart } = data;

                // render html
                container.innerHTML = `
                    <img src="${product.main_image_path || '/images/products/placeholder.png'}" alt="product image" width="150">
                    <h3>${product.product_name || 'Nama Produk'}</h3>
                    <p>Kategori: 
                        ${categories && categories.length > 0 ? categories.map(c => c.name).join(', ') : '-'}
                    </p>
                    <p>Harga: Rp${Number(product.price || 0).toLocaleString('id-ID')}</p>
                    <p>Stok: ${product.stock ?? 'N/A'}</p>
                    <div>Deskripsi: ${product.description || '-'}</div> 
                    
                    <div class="quantity-control">
                        <button id="dec-btn">-</button>
                        <input id="quantity-input" type="number" value="0" min="0" max="${product.stock || 0}">
                        <button id="inc-btn">+</button>
                    </div>
                `;

                
                if (session === "BUYER") {
                    container.innerHTML += `
                        <button id="cart-btn" data-product-id="${product.product_id}">Tambahkan ke Keranjang</button>
                        <button id="redirect-to-cart-btn" onclick="window.location.href='/cart.php'">Lihat Keranjang</button> 
                    `;
                } else { // utk guest
                    container.innerHTML += `
                        <p>
                            <a href="/login.php">Login</a> untuk menambahkan ke keranjang!
                        </p>
                    `;
                }
                
                container.innerHTML += `
                    <hr>
                    <h3>Informasi Toko</h3>
                    <p><strong><a href="/store_details.php?id=${store.store_id}">${store.store_name || 'Nama Toko'}</a></strong></p> 
                    <p>${store.store_description || '-'}</p>
                `;

                setupQuantityControls(product.stock, cart.quantity);

                // --- GANTI LOGIKA ADD TO CART ---
                const cartBtn = document.getElementById("cart-btn");
                const quantityInput = document.getElementById("quantity-input");

                if (cartBtn && quantityInput) {
                    cartBtn.addEventListener("click", () => {
                        const quantity = parseInt(quantityInput.value) || 0;
                        const productIdFromButton = cartBtn.getAttribute('data-product-id');

                        cartBtn.disabled = true;
                        cartBtn.textContent = 'Memproses...';

                        const xhrUpdateCart = new XMLHttpRequest();
                        xhrUpdateCart.open("POST", "/api/update_cart_item.php", true);
                        xhrUpdateCart.setRequestHeader("Content-Type", "application/json");

                        xhrUpdateCart.onload = function() {
                            cartBtn.disabled = false; // Enable lagi
                            cartBtn.textContent = 'Tambahkan ke Keranjang';

                            if (xhrUpdateCart.status >= 200 && xhrUpdateCart.status < 300) {
                                try {
                                    const updateData = JSON.parse(xhrUpdateCart.responseText);
                                    if (updateData.success) {
                                        alert(updateData.message); // alert sementara
                                        updateNavbarCartCount(updateData.cartCount); 
                                    } else {
                                        alert("Gagal: " + updateData.message);
                                    }
                                } catch(e) { alert("Format respons update keranjang tidak valid."); }
                            } else {
                                alert(`Error ${xhrUpdateCart.status}: Gagal memperbarui keranjang.`);
                            }
                        };

                        xhrUpdateCart.onerror = function() {
                             cartBtn.disabled = false;
                             cartBtn.textContent = 'Tambahkan ke Keranjang';
                             alert("Error jaringan saat memperbarui keranjang.");
                        };
                        
                        xhrUpdateCart.send(JSON.stringify({
                            product_id: productIdFromButton,
                            quantity: quantity
                        }));
                    });
                }

            } catch (e) {
                console.error("Error parsing product details JSON:", e);
                container.innerHTML = '<h3>Terjadi kesalahan saat memproses data produk.</h3>';
            }
        } else {
            console.error('Error loading product details:', xhrLoad.statusText);
            let errorMsg = `Gagal memuat produk (Status: ${xhrLoad.status}).`;
            try {
                const errData = JSON.parse(xhrLoad.responseText);
                errorMsg = errData.error || errorMsg;
            } catch(e){}
            container.innerHTML = `<h3>${errorMsg}</h3>`;
        }
    };

    xhrLoad.onerror = function() {
        console.error('Network Error loading product details');
        container.innerHTML = '<h3>Tidak dapat terhubung ke server untuk memuat produk.</h3>';
    };

    xhrLoad.send();

});