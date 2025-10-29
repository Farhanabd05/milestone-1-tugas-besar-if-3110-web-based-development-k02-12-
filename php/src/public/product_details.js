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
    fetch(`/api/get_product_details.php?store_id=${storeId}&product_id=${productId}`)
        .then(res => res.json())
        .then(data =>{
            if(data.error){
                container.innerHTML=`<h3>${data.error}</h3>`;
                return;
            }
            const {product, categories, store} = data;

            container.innerHTML=`
            <img src="${product.main_image_path}" alt="product image" width="150">
            <h3>${product.product_name}</h3>
            <ul>
                ${categories.map(c=>`<li>${c.name}</li>`).join('')}
            </ul>
            <p>Rp${Number(product.price).toLocaleString('id-ID')}</p>
            <p>Stok: ${product.stock}</p>
            <p>${product.description}</p>
            
            <hr>
            <h3>${store.store_name}</h3>
            <p>${store.store_description}</p>
            `;
        }).catch(err=>{
            console.error(err);
            container.innerHTML = `<h3>Gagal memuat produk</h3>`;
        });
});