
let currentStatus = 'all'; 
function confirmReceipt(orderId) {
    if (confirm(`Apakah Anda yakin ingin mengonfirmasi penerimaan pesanan #${orderId}?`)) {
        const cardElement = event.target.closest('.order-card');
        const confirmButton = event.target;
        const actionContainer = document.getElementById(`actions-${orderId}`); 
        const statusBadge = cardElement ? cardElement.querySelector('.status-badge') : null;

        if (confirmButton) { 
            confirmButton.disabled = true;
            confirmButton.textContent = 'Memproses...';
        }

        const xhr = new XMLHttpRequest();
        xhr.open('POST', '/api/confirm_receipt.php', true);
        xhr.setRequestHeader('Content-Type', 'application/json');

        xhr.onload = function() {
            let responseData = null;
            try { responseData = JSON.parse(xhr.responseText); } 
            catch(e) {alert('Format respons server tidak valid.'); enableButton(); return; }

            if (xhr.status >= 200 && xhr.status < 300 && responseData.success) {
                alert(responseData.message);
                // Update UI
                if (statusBadge) {
                    statusBadge.textContent = 'Received';
                    statusBadge.className = 'status-badge status-received'; 
                }
                if (actionContainer) { actionContainer.remove(); }
            } else {alert('Gagal konfirmasi: ' + (responseData.message || `Error ${xhr.status}`)); enableButton(); }
        };
        xhr.onerror = function() {alert('Tidak dapat terhubung ke server.'); enableButton(); };
        xhr.send(JSON.stringify({ order_id: orderId }));
        function enableButton() {
            if (confirmButton) {
                confirmButton.disabled = false;
                confirmButton.textContent = 'Konfirmasi Terima Barang';
            }
        }
    }
}


function renderOrders(orders) {
    const orderListContainer = document.getElementById('order-list');
    orderListContainer.innerHTML = ''; 

     if (orders.length === 0) {
         orderListContainer.innerHTML = '<p>Tidak ada pesanan untuk ditampilkan dengan filter ini.</p>';
         return;
    }

    const nowTimestamp = Date.now(); 

    orders.forEach(order => {
        let itemsHtml = '';
        order.items.forEach(item => {
             const itemTotal = (Number(item.price_at_order) || 0) * (Number(item.quantity) || 0);
             itemsHtml += `
                <div class="item">
                    <img src="${item.main_image_path || '/images/products/placeholder.png'}" alt="${item.product_name || ''}">
                    <div class="item-details">
                        <strong>${item.product_name || 'Nama Produk'}</strong>
                        <span>${item.quantity || 0} barang x Rp ${Number(item.price_at_order || 0).toLocaleString('id-ID')}</span>
                    </div>
                    <div class="item-price">
                        Rp ${itemTotal.toLocaleString('id-ID')}
                    </div>
                </div>`;
        });
        
        // Cek apakah tombol konfirmasi harus ditampilkan
        let confirmButtonHtml = '';
        let showConfirmButton = false;
        if (order.status === 'on_delivery' && order.delivery_time) {
            // Bandingkan timestamp (konversi string DB ke JS Date)
            const deliveryTimestamp = new Date(order.delivery_time.replace(' ', 'T')).getTime(); // Format agar JS Date paham
            if (nowTimestamp >= deliveryTimestamp) {
                showConfirmButton = true;
            }
        }
        
        if (showConfirmButton) {
            confirmButtonHtml = `
                <div class="order-actions" id="actions-${order.order_id}"> 
                    <button type="button" onclick="confirmReceipt(${order.order_id})">
                        Konfirmasi Terima Barang
                    </button>
                </div>
            `;
        }

        const orderCardHtml = `
            <div class="order-card">
                <div class="order-header">
                    <div>
                        <h3>Pesanan #${order.order_id}</h3>
                        <span>Toko: ${order.store_name || 'Nama Toko'}</span>
                    </div>
                    <div>
                        <span class="status-badge status-${order.status || 'unknown'}">
                            ${(order.status || 'unknown').replace(/_/g, ' ').replace(/\b\w/g, l => l.toUpperCase())}
                        </span>
                        <br>
                        <span style="text-align: right; display: block; margin-top: 5px;">
                            ${new Date(order.created_at).toLocaleString('id-ID', { dateStyle: 'medium', timeStyle: 'short' })}
                        </span>
                    </div>
                </div>
                <div class="order-body">
                    ${itemsHtml}
                </div>
                <div class="order-footer">
                    <strong>Total Pesanan: Rp ${Number(order.total_price || 0).toLocaleString('id-ID')}</strong>
                </div>
                ${confirmButtonHtml} </div>
        `;
        orderListContainer.innerHTML += orderCardHtml;
    });
}


// Fungsi untuk mengambil data (AJAX GET)
function fetchAndRenderHistory(status = 'all') {
    const orderListContainer = document.getElementById('order-list');
    const loadingIndicator = document.getElementById('loading-indicator');

    loadingIndicator.style.display = 'block';
    orderListContainer.innerHTML = ''; 

    currentStatus = status; // Simpan status filter

    const apiUrl = `/order_history.php?status=${status}`; // call halaman itu sendiri

    const xhr = new XMLHttpRequest();
    xhr.open('GET', apiUrl, true);
    // === TAMBAHKAN HEADER AJAX ===
    xhr.setRequestHeader('X-Requested-With', 'XMLHttpRequest'); 
    // =============================

    xhr.onload = function() {
        loadingIndicator.style.display = 'none';
        if (xhr.status >= 200 && xhr.status < 300) {
            try {
                const response = JSON.parse(xhr.responseText); 
                if (response.success) {
                    renderOrders(response.orders); // call fungsi render
                } else {
                     orderListContainer.innerHTML = `<p style="color: red;">${response.message || 'Gagal memuat riwayat.'}</p>`;
                }
            } catch (e) {
                orderListContainer.innerHTML = '<p style="color: red;">Format respons server tidak valid.</p>';
                console.error('Error parsing JSON:', e);
                console.error('Response text:', xhr.responseText);
            }
        } else { 
            orderListContainer.innerHTML = `<p style="color: red;">Gagal memuat riwayat (Status: ${xhr.status}).</p>`;
            console.error('Error loading order history:', xhr.statusText);
        }
    };

    xhr.onerror = function() {
        loadingIndicator.style.display = 'none';
        orderListContainer.innerHTML = '<p style="color: red;">Tidak dapat terhubung ke server.</p>';
        console.error('Network error while loading order history.');
    };
    xhr.send();
}

// even listener DOMContentLoaded
document.addEventListener('DOMContentLoaded', () => {
    const statusFilter = document.getElementById('status-filter');
    
    // call API saat halaman dimuat
    fetchAndRenderHistory('all'); 

    // call API lagi saat filter berubah
    statusFilter.addEventListener('change', (event) => {
        fetchAndRenderHistory(event.target.value); 
    });
});