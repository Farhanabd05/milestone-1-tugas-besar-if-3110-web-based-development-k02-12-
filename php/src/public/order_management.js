
function renderOrders(orders) {
    const orderListContainer = document.getElementById('order-list');
    orderListContainer.innerHTML = ''; // Kosongkan dulu

     if (orders.length === 0) {
         orderListContainer.innerHTML = '<p>Tidak ada pesanan untuk ditampilkan dengan filter ini.</p>';
         return;
    }

    orders.forEach(order => {
        let itemsHtml = '';
        order.items.forEach(item => {
             const itemTotal = (Number(item.price_at_order) || 0) * (Number(item.quantity) || 0);
             itemsHtml += `...`; // (Sama seperti sebelumnya)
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

        let actionButtonsHtml = '';
        if (order.status === 'waiting_approval') {
            actionButtonsHtml = `...`; // (Sama seperti sebelumnya)
            actionButtonsHtml = `
                <button onclick="approveOrder(${order.order_id})">Approve</button>
                <button onclick="rejectOrder(${order.order_id})">Reject</button>
            `;
        } else if (order.status === 'approved') {
            actionButtonsHtml = `...`; // (Sama seperti sebelumnya)
             actionButtonsHtml = `
                <button onclick="setDelivery(${order.order_id})">Kirim Barang</button>
            `;
        }

        const orderCardHtml = `
            <div class="order-card">
                <div class="order-header">
                    <div>
                        <h3>Pesanan #${order.order_id}</h3>
                        <span>Pembeli: ${order.buyer_name || 'Tanpa Nama'}</span>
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
                ${actionButtonsHtml ? `<div class="order-actions">${actionButtonsHtml}</div>` : ''}
            </div>
        `;
        orderListContainer.innerHTML += orderCardHtml;
    });
}

// fungsi untuk ngambil data
function fetchAndRenderOrders(status='all'){
    const orderListContainer=document.getElementById('order-list');
    const loadingIndicator=document.getElementById('loading-indicator');

    loadingIndicator.style.display = 'block';
    orderListContainer.innerHTML = ''; // Kosongkan

    const apiUrl = `/api/get_seller_orders.php?status=${status}`;
    
    const xhr = new XMLHttpRequest();
    xhr.open('GET', apiUrl, true);

    xhr.onload=function(){
      loadingIndicator.style.display='none';
      if(xhr.status>=200 && xhr.status<300){
          try{
			const orders=JSON.parse(xhr.responseText);
			renderOrders(orders);
		  } catch (e){
			console.error('Error parsing JSON:',e);
			orderListContainer.innerHTML=`<p style="color: red;">Terjadi kesalahan format data dari server.</p>`;
		  }
      } else{
		let errorMsg=`Gagal memuat pesanan (Status: ${xhr.status})`;
		try{
			const errData=JSON.parse(xhr.responseText);
			errorMsg = errData.message || errorMsg;
		} catch(e){}
			console.error('Error memuat pesanan:', xhr.statusText);
            orderListContainer.innerHTML = `<p style="color: red;">${errorMsg}</p>`;
	  }
    };
	xhr.onerror = function() {
        loadingIndicator.style.display = 'none';
        console.error('Network Error');
        orderListContainer.innerHTML = `<p style="color: red;">Tidak dapat terhubung ke server.</p>`;
    };

    xhr.send();
}

document.addEventListener('DOMContentLoaded', () => {
    const statusFilter = document.getElementById('status-filter');
    fetchAndRenderOrders('all');
    statusFilter.addEventListener('change', (event) => {
        fetchAndRenderOrders(event.target.value);
    });
});

function approveOrder(orderId) {
	const cardElement = event.target.closest('.order-card'); // Cari kartu order terdekat
    if (!cardElement) return; // Pengaman jika elemen tidak ditemukan

    const approveButton = cardElement.querySelector('button[onclick^="approveOrder"]');
    const rejectButton = cardElement.querySelector('button[onclick^="rejectOrder"]');
    const actionContainer = cardElement.querySelector('.order-actions');
    const statusBadge = cardElement.querySelector('.status-badge');

    // Disable tombol
    if (approveButton) {
         approveButton.disabled = true;
         approveButton.textContent = 'Approving...';
    }
    if (rejectButton) rejectButton.disabled = true;

    const xhr = new XMLHttpRequest();
    xhr.open('POST', '/api/approve_order.php', true);
    xhr.setRequestHeader('Content-Type', 'application/json');

    xhr.onload = function() {
        let responseData = null;
        try {
            responseData = JSON.parse(xhr.responseText);
        } catch(e) {
            alert('Format respons server tidak valid.');
            approveButton.disabled = false; // enable lagi jika error parsing
            approveButton.textContent = 'Approve';
            if (rejectButton) rejectButton.disabled = false;
            return;
        }

        if (xhr.status >= 200 && xhr.status < 300 && responseData.success) {
            alert(responseData.message);
            // refresh daftar order agar status dan tombol berubah
            // Ambil status filter yg aktif saat ini
            const currentStatusFilter = document.getElementById('status-filter').value;
            fetchAndRenderOrders(currentStatusFilter); 
        } else {
            alert('Gagal menyetujui pesanan: ' + (responseData.message || `Error ${xhr.status}`));
            approveButton.disabled = false;
            approveButton.textContent = 'Approve';
             if (rejectButton) rejectButton.disabled = false;
        }
    };

    xhr.onerror = function() {
        alert('Tidak dapat terhubung ke server.');
        approveButton.disabled = false;
        approveButton.textContent = 'Approve';
         if (rejectButton) rejectButton.disabled = false;
    };

    // Kirim order_id dalam format JSON
    xhr.send(JSON.stringify({ order_id: orderId }));
}

function rejectOrder(orderId) {
    const reason = prompt(`Masukkan alasan menolak pesanan #${orderId} (Wajib diisi):`);

    // hentikan jika user cancel atau tidak mengisi alasan
    if (reason === null || reason.trim() === '') {
        if (reason !== null) { // Tampilkan pesan hanya jika tidak cancel
            alert('Alasan penolakan wajib diisi.');
        }
        return; 
    }

    // cari elemen-elemen spesifik untuk order ini
    const cardElement = event.target.closest('.order-card');
    if (!cardElement) return;

    const approveButton = cardElement.querySelector('button[onclick^="approveOrder"]');
    const rejectButton = cardElement.querySelector('button[onclick^="rejectOrder"]');
    const actionContainer = cardElement.querySelector('.order-actions');
    const statusBadge = cardElement.querySelector('.status-badge');

    // disable tombol
    if (approveButton) approveButton.disabled = true;
    if (rejectButton) {
         rejectButton.disabled = true;
         rejectButton.textContent = 'Rejecting...';
    }

    const xhr = new XMLHttpRequest();
    xhr.open('POST', '/api/reject_order.php', true);
    xhr.setRequestHeader('Content-Type', 'application/json');

    xhr.onload = function() {
        let responseData = null;
        try {
            responseData = JSON.parse(xhr.responseText);
        } catch(e) { alert('Format respons server tidak valid.'); enableButtons(); return;}

        if (xhr.status >= 200 && xhr.status < 300 && responseData.success) {
            alert(responseData.message);

            if (statusBadge) {
                statusBadge.textContent = 'Rejected';
                statusBadge.className = 'status-badge status-rejected';
            }
            // 2. Hapus Tombol Aksi
            if (actionContainer) {
                actionContainer.innerHTML = ''; 
            }
             // Opsional: Anda bisa tambahkan alasan reject di UI jika mau
			$alasan = document.createElement('p');
			$alasan.textContent = `Alasan penolakan: ${reason.trim()}`;
			cardElement.appendChild($alasan);
        } else {
            alert('Gagal menolak pesanan: ' + (responseData.message || `Error ${xhr.status}`)); enableButtons();
        }
    };

    xhr.onerror = function() {alert('Tidak dapat terhubung ke server.'); enableButtons();};

    // Kirim order_id DAN reason dalam format JSON
    xhr.send(JSON.stringify({ order_id: orderId, reason: reason.trim() }));

    // Fungsi helper untuk mengaktifkan tombol kembali jika error
    function enableButtons() {
        if (approveButton) approveButton.disabled = false;
        if (rejectButton) {
             rejectButton.disabled = false;
             rejectButton.textContent = 'Reject';
        }
    }
}

function setDelivery(orderId) {
    // minta estimasi waktu
    const estimate = prompt(`Masukkan estimasi waktu sampai (misal: "2 hari", "besok", "3 jam") untuk pesanan #${orderId}:`);

    if (estimate === null || estimate.trim() === '') {
         if (estimate !== null) {
            alert('Estimasi waktu wajib diisi.');
        }
        return;
    }

    // ari elemen-elemen spesifik
    const cardElement = event.target.closest('.order-card');
    if (!cardElement) return;

    const deliveryButton = cardElement.querySelector('button[onclick^="setDelivery"]');
    const actionContainer = cardElement.querySelector('.order-actions');
    const statusBadge = cardElement.querySelector('.status-badge');

    // disable tombol
    if (deliveryButton) {
        deliveryButton.disabled = true;
        deliveryButton.textContent = 'Processing...';
    }

    const xhr = new XMLHttpRequest();
    xhr.open('POST', '/api/set_delivery.php', true);
    xhr.setRequestHeader('Content-Type', 'application/json');

    xhr.onload = function() {
        let responseData = null;
        try {
            responseData = JSON.parse(xhr.responseText);
        } catch(e) {alert('Format respons server tidak valid.'); enableButton(); return; }

        if (xhr.status >= 200 && xhr.status < 300 && responseData.success) {
            alert(responseData.message);

            // --- Update UI Langsung ---
            // ubah Status Badge
            if (statusBadge) {
                statusBadge.textContent = 'On Delivery';
                statusBadge.className = 'status-badge status-on_delivery';
            }
            // hapus Tombol Aksi (atau ganti dengan info delivery)
            if (actionContainer) {
                // kita apus tombolnya abis dikirim
                actionContainer.innerHTML = '<i>Sedang dikirim...</i>';
            }

        } else {
            alert('Gagal mengatur pengiriman: ' + (responseData.message || `Error ${xhr.status}`)); enableButton();
        }
    };

    xhr.onerror = function() { alert('Tidak dapat terhubung ke server.'); enableButton();};

    xhr.send(JSON.stringify({ order_id: orderId, delivery_estimate: estimate.trim() }));

    function enableButton() {
        if (deliveryButton) {
             deliveryButton.disabled = false;
             deliveryButton.textContent = 'Kirim Barang';
        }
    }
}