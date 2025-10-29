function showSkeletons(){
    const container = document.getElementById("product-details");
    
    container.innerHTML = `
    <div class="skeleton-card">Now loading...</div>
    `;
    
}

function setupQuantityControls(stock){
    const input = document.getElementById("quantity-input");
    const incBtn = document.getElementById("inc-btn");
    const decBtn = document.getElementById("dec-btn");
    const addToCart = document.getElementById("cart-btn");

    if(stock===0){
        input.disabled = true;
        addToCart.disabled = true;
    }else{
        input.disabled = false;
        addToCart.disabled = false;
    }

    function clamp(val){
        return Math.min(Math.max(val,0), stock);
    }
    function update(newVal){
        input.value = clamp(newVal);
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
}

document.addEventListener("DOMContentLoaded", ()=>{
    const params = new URLSearchParams(window.location.search);
    const storeId = params.get("store_id");
    const productId = params.get("product_id");

    // just in case validation on php didnt work
    if(!storeId||!productId){
        window.location.href = "/discovery.php";
        return;
    }

    const container = document.getElementById("product-details");

    showSkeletons();
    
    fetch(`/api/get_product_details.php?store_id=${storeId}&product_id=${productId}`)
        .then(res => res.json())
        .then(data =>{
            if(data.error){
                container.innerHTML=`<h3>${data.error}</h3>`;
                return;
            }
            const {session, product, categories, store, cart} = data;

            container.innerHTML=`
            <img src="${product.main_image_path}" alt="product image" width="150">
            <h3>${product.product_name}</h3>
            <ul>
                ${categories.map(c=>`<li>${c.name}</li>`).join('')}
            </ul>
            <p>Rp${Number(product.price).toLocaleString('id-ID')}</p>
            <p>Stok: ${product.stock}</p>
            <p>${product.description}</p>
            
            <div class="quantity-control">
                <button id="dec-btn">-</button>
                <input id="quantity-input" type="number" value="${cart.quantity}" min="0" max="${product.stock}">
                <button id="inc-btn">+</button>
            </div>
            `;
            
            if(session==="buyer"){
                container.innerHTML += `
                    <button id="cart-btn" data-product-id="${product.product_id}">Tambahkan ke Keranjang</button>
                    <button id="redirect-to-cart-btn">Lihat Keranjang</button>
                `;
            } else {
                container.innerHTML += `
                    <button>Login Untuk Menambahkan ke Keranjang!</button>
                `;
            }
            container.innerHTML +=`
            <hr>
            <h3>${store.store_name}</h3>
            <p>${store.store_description}</p>
            `;

            setupQuantityControls(product.stock);
            
            // handling cart-btn on click
            const cartBtn = document.getElementById("cart-btn");
            const input = document.getElementById("quantity-input");
            if(cartBtn){
                cartBtn.addEventListener("click", ()=>{
                    const quantity=parseInt(input.value) || 0;

                    fetch("/api/update_cart_item.php", {
                        method: "POST",
                        headers: {"Content-Type":"application/json"},
                        body: JSON.stringify({
                            product_id: product.product_id,
                            quantity: quantity
                        })
                    })
                    .then(res=>res.json())
                    .then(data=>{
                        if(data.success){
                            alert("TODO: TOAST NOTIFICATION DESIGN");
                        }
                    })
                })
            }
        }).catch(err=>{
            console.error(err);
            container.innerHTML = `<h3>Gagal memuat produk</h3>`;
        });
});