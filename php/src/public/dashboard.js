document.addEventListener('DOMContentLoaded', () => {
    const storeInfoContainer = document.getElementById('store-info-section');
    const statsGridContainer = document.getElementById('stats-grid-section');
    const loadingStore = document.getElementById('loading-store');
    const loadingStats = document.getElementById('loading-stats');

    // ambil tombol aksi
    const manageProductsBtn = document.getElementById('manage-products-btn');
    const viewOrdersBtn = document.getElementById('view-orders-btn');
    const addProductBtn = document.getElementById('add-product-btn');

    // untuk membuat kartu statistik
    function createStatCard(title, value) {
        return `
            <div class="stat-card">
                <h3>${title}</h3>
                <div class="value">${value}</div>
            </div>
        `;
    }

    // panggil API untuk mendapatkan data dashboard
    const xhr = new XMLHttpRequest();
    xhr.open('GET', '/api/get_dashboard_stats.php', true);

    xhr.onload = function() {
        // sembunyiin pesan loading awal
        if (loadingStore) loadingStore.style.display = 'none';
        if (loadingStats) loadingStats.style.display = 'none';

        if (xhr.status >= 200 && xhr.status < 300) {
            try {
                const response = JSON.parse(xhr.responseText);
                if (response.success) {
                    const stats = response.stats;

                    // tampilin Info Toko
                    if (stats.store_info) {
                        storeInfoContainer.innerHTML = `
                            <h2>${stats.store_info.store_name || 'Nama Toko'}</h2>
                            <p>${stats.store_info.store_description || '<i>Deskripsi belum diisi.</i>'}</p>
                            <p><strong>Saldo Toko:</strong> Rp ${(stats.store_info.balance || 0).toLocaleString('id-ID')}</p>
                            `;
                    } else {
                         storeInfoContainer.innerHTML = '<p style="color:red;">Gagal memuat info toko.</p>';
                    }

                    // tampilin Kartu Statistik
                    statsGridContainer.innerHTML = ''; // Kosongkan
                    statsGridContainer.innerHTML += createStatCard('Total Produk Aktif', stats.total_products ?? 0);
                    statsGridContainer.innerHTML += createStatCard('Pesanan Pending', stats.pending_orders ?? 0);
                    statsGridContainer.innerHTML += createStatCard('Produk Stok Menipis (<10)', stats.low_stock_products ?? 0);
                    statsGridContainer.innerHTML += createStatCard('Total Pendapatan (Received)', `Rp ${(stats.total_revenue ?? 0).toLocaleString('id-ID')}`);

                } else {
                    // tampilin pesan error dari API jika success = false
                    storeInfoContainer.innerHTML = `<p style="color:red;">Error: ${response.message || 'Gagal memuat data.'}</p>`;
                    statsGridContainer.innerHTML = '';
                }
            } catch (e) {
                console.error('Error parsing JSON:', e);
                storeInfoContainer.innerHTML = '<p style="color:red;">Format data dari server tidak valid.</p>';
                statsGridContainer.innerHTML = '';
            }
        } else {
            // tampilin pesan error jika status HTTP bukan 2xx
             let errorMsg = `Gagal memuat data (Status: ${xhr.status}).`;
             try {
                 const errData = JSON.parse(xhr.responseText);
                 errorMsg = errData.message || errorMsg;
             } catch(e){}
            console.error('Error memuat data dashboard:', xhr.statusText);
            storeInfoContainer.innerHTML = `<p style="color:red;">${errorMsg}</p>`;
            statsGridContainer.innerHTML = '';
        }
    };

    xhr.onerror = function() {
         if (loadingStore) loadingStore.style.display = 'none';
         if (loadingStats) loadingStats.style.display = 'none';
        console.error('Network Error');
        storeInfoContainer.innerHTML = '<p style="color:red;">Tidak dapat terhubung ke server.</p>';
        statsGridContainer.innerHTML = '';
    };

    xhr.send();

    // tambahin event listener untuk tombol aksi
    if(manageProductsBtn) {
        manageProductsBtn.onclick = () => { window.location.href = '/product_management.php'; }; // arahin ke halaman manajemen produk
    }
     if(viewOrdersBtn) {
        viewOrdersBtn.onclick = () => { window.location.href = '/order_management.php'; }; // arahin ke halaman manajemen order
    }
     if(addProductBtn) {
        addProductBtn.onclick = () => { window.location.href = '/add_product.php'; }; // arahin ke halaman tambah produk
    }
});