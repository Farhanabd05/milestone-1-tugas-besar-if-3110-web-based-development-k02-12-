function renderCheckoutPage(checkoutData) {
    const buyerInfoContainer = document.getElementById('buyer-info');
    const orderSummaryContainer = document.getElementById('order-summary');
    const totalSummaryContainer = document.getElementById('total-summary');
    const checkoutButton = document.getElementById('checkout-button');

    buyerInfoContainer.innerHTML = '';
    orderSummaryContainer.innerHTML = '';
    totalSummaryContainer.innerHTML = '';

    const buyer = checkoutData.buyer_info;
    const stores = checkoutData.stores;
    let grandTotal = 0;

    buyerInfoContainer.innerHTML = `
        <p><strong>Alamat Pengiriman:</strong> <span id="shipping-address">${buyer.address || 'Alamat belum diisi'}</span></p>
        <p><strong>Saldo Anda:</strong> Rp ${(buyer.current_balance || 0).toLocaleString('id-ID')}</p>
    `;

    if (!stores || stores.length === 0) {
        orderSummaryContainer.innerHTML = '<p>Keranjang Anda kosong.</p>';
        checkoutButton.disabled = true;
        totalSummaryContainer.innerHTML = '<p>Total Belanja: Rp 0</p>';
        return; // Hentikan fungsi jika keranjang kosong
    }

    stores.forEach(store => {
        let storeSubtotal = 0;
        let itemsHtml = '';

        store.items.forEach(item => {
            const price = Number(item.price) || 0;
            const quantity = Number(item.quantity) || 0;
            const itemTotal = price * quantity;
            storeSubtotal += itemTotal;

            itemsHtml += `
                <div class="item">
                    <img src="${item.thumbnail_path || '/images/products/placeholder.png'}" alt="${item.product_name || 'Nama Produk'}">
                    <div><strong>${item.product_name || 'Nama Produk'}</strong><br>${quantity} x Rp ${price.toLocaleString('id-ID')}</div>
                    <div>Rp ${itemTotal.toLocaleString('id-ID')}</div>
                </div>
            `;
        });

        const storeGroupHtml = `
            <div class="store-group">
                <h4>${store.store_name || 'Nama Toko'}</h4>
                ${itemsHtml}
                <strong class="store-subtotal">Subtotal Toko: Rp ${storeSubtotal.toLocaleString('id-ID')}</strong>
            </div>
        `;
        orderSummaryContainer.innerHTML += storeGroupHtml;
        grandTotal += storeSubtotal;
    });

    totalSummaryContainer.innerHTML = `<p>Total Belanja: Rp ${grandTotal.toLocaleString('id-ID')}</p>`;
    const currentBalance = Number(buyer.current_balance) || 0;
    if (currentBalance < grandTotal) {
        totalSummaryContainer.innerHTML += `<p style="color: red;">Saldo tidak cukup!</p>`;
        checkoutButton.disabled = true;
    } else {
        totalSummaryContainer.innerHTML += `<p>Sisa Saldo: Rp ${(currentBalance - grandTotal).toLocaleString('id-ID')}</p>`;
        checkoutButton.disabled = false;
    }
}

document.addEventListener('DOMContentLoaded', () => {
    const checkoutButton = document.getElementById('checkout-button');
    const orderSummaryContainer = document.getElementById('order-summary'); // Untuk pesan loading

    orderSummaryContainer.innerHTML = '<p>Memuat data keranjang...</p>';
    checkoutButton.disabled = true;

    fetch('/api/get_checkout_data.php')
        .then(response => {
            if (!response.ok) {
                return response.json().then(err => { throw new Error(err.message || 'Gagal memuat data.'); });
            }
            return response.json(); // Jika sukses (200 OK)
        })
        .then(dataFromApi => {
            renderCheckoutPage(dataFromApi);
        })
        .catch(error => {
            console.error('Error memuat data checkout:', error);
            orderSummaryContainer.innerHTML = `<p style="color: red;">Terjadi kesalahan saat memuat keranjang: ${error.message}</p>`;
            checkoutButton.disabled = true;
        });

    checkoutButton.addEventListener('click', () => {
        checkoutButton.disabled = true;
        checkoutButton.textContent = "Memproses...";

        const dataToSend = {
            shipping_address: document.getElementById('shipping-address').textContent
        };

        fetch('/api/checkout_process.php', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(dataToSend) // Hanya kirim alamat
        })
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                alert('Checkout berhasil! Pesanan Anda sedang diproses.');
                window.location.href = '/order_history.php';
            } else {
                alert('Checkout GAGAL: ' + data.message);
                checkoutButton.disabled = false;
                checkoutButton.textContent = "Bayar Sekarang";
            }
        })
        .catch(error => {
            console.error('Error:', error);
            alert('Terjadi kesalahan. Silakan coba lagi.');
            checkoutButton.disabled = false;
            checkoutButton.textContent = "Bayar Sekarang";
        });
    });
});