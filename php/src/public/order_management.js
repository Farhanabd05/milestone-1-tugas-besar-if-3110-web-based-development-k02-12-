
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
    alert(`TODO: Approve Order ID ${orderId}`);
}

function rejectOrder(orderId) {
    const reason = prompt(`Masukkan alasan menolak pesanan #${orderId}:`);
    if (reason) {
        alert(`TODO: Reject Order ID ${orderId} dengan alasan: ${reason}`);
    }
}

function setDelivery(orderId) {
    const deliveryTime = prompt(`Masukkan estimasi waktu sampai (misal: 2 hari) untuk pesanan #${orderId}:`);
     if (deliveryTime) {
        alert(`TODO: Set delivery untuk Order ID ${orderId} waktu: ${deliveryTime}`);
    }
}