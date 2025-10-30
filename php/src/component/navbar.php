
<style>
    .modal-overlay {
        display: none; /* Sembunyi by default */
        position: fixed; 
        z-index: 1000; 
        left: 0;
        top: 0;
        width: 100%;
        height: 100%;
        overflow: auto; 
        background-color: rgba(0,0,0,0.4); 
    }
    .modal-content {
        background-color: #fefefe;
        margin: 15% auto; 
        padding: 20px;
        border: 1px solid #888;
        width: 80%;
        max-width: 400px; /* Lebih kecil untuk top-up */
        border-radius: 8px;
        box-shadow: 0 4px 8px 0 rgba(0,0,0,0.2);
    }
    .modal-content h3 {
        margin-top: 0;
    }
    .modal-content input[type="number"] { /* Spesifik ke number */
        width: 95%;
        padding: 10px;
        margin-bottom: 15px;
        font-size: 1em;
    }
    .modal-actions {
        text-align: right;
    }
    .modal-actions button {
        padding: 8px 15px;
        cursor: pointer;
        border-radius: 5px;
        border: 1px solid #ccc;
    }
    #topup-ok-btn { /* ID spesifik */
        background-color: #28a745; /* Warna hijau untuk top-up */
        color: white;
        border-color: #28a745;
    }
    #topup-cancel-btn { /* ID spesifik */
        background-color: #eee;
    }
</style>
<nav>
     <ul>
         <li><a href="/discovery.php">LOGO</a></li>
         
        <?php if ($userRole === 'BUYER'): ?>
            <li>
                <a href="/cart.php">
                    Keranjang 
                    (<span id="cart-badge" style="display: <?= $cartCount > 0 ? 'inline-block' : 'none' ?>;">
                         <?= $cartCount ?>
                    </span>)
                </a>
            </li>
            <li>
                <a href="#" onclick="openTopUpModal()">
                    Saldo: Rp<?= number_format($balance, 0, ',', '.') ?> (Top-up)
                </a>
            </li>
            <li><a href="/profile.php">Profile</a></li> 
            <li><a href="#" onclick="logout()">Logout</a></li>
 
        <?php elseif ($userRole === 'SELLER'): ?>
            <li><a href="/dashboard.php">Dashboard</a></li>
            <li><a href="/product_management.php">Produk</a></li>
            <li><a href="/order_management.php">Orders</a></li>
            <li>Saldo Toko: Rp<?= number_format($storeBalance, 0, ',', '.') ?></li>
            <li><a href="#" onclick="logout()">Logout</a></li>

         <?php else: ?>
             <li><a href="/login.php">Login</a></li>
             <li><a href="/register.php">Daftar</a></li>
         <?php endif; ?>
     </ul>
 </nav>

<div id="topup-modal-overlay" class="modal-overlay">
    <div class="modal-content">
        <h3 id="topup-modal-title">Top-up Saldo</h3>
        <div class="form-group">
            <label for="topup-modal-input">Masukkan Jumlah Top-up:</label>
            <input type="number" id="topup-modal-input" placeholder="Input Tidak Boleh Kosong">
        </div>
        <div class="modal-actions">
            <button type="button" id="topup-cancel-btn">Batal</button>
            <button type="button" id="topup-ok-btn">Top-up Sekarang</button>
        </div>
    </div>
</div>
<script>
    function logout() {
        if (confirm('Apakah Anda yakin ingin logout?')) {
            const xhr = new XMLHttpRequest();
            xhr.open('POST', '/api/logout.php', true); 
            xhr.onload = function() {
                if (xhr.status >= 200 && xhr.status < 300) {
                    try {
                        const response = JSON.parse(xhr.responseText);
                        if (response.success) {
                            alert('Anda telah logout.');
                            window.location.href = '/login.php';
                        } else { alert('Logout gagal: ' + response.message); }
                    } catch (err) { alert('Gagal memproses respons logout.'); }
                } else { alert('Gagal menghubungi server untuk logout.'); }
            };
            xhr.onerror = function() { alert('Error jaringan saat mencoba logout.'); };
            xhr.send();
        }
    }

    function openTopUpModal() {
        const modalOverlay = document.getElementById('topup-modal-overlay');
        const modalInput = document.getElementById('topup-modal-input');
        const okBtn = document.getElementById('topup-ok-btn');
        const cancelBtn = document.getElementById('topup-cancel-btn');

        if (!modalOverlay || !modalInput || !okBtn || !cancelBtn) {
            console.error('Elemen modal top-up tidak ditemukan!');
            return;
        }
        
        modalInput.value = '';
        modalOverlay.style.display = 'block'; 
        modalInput.focus();

        // Tombol "OK" (Top-up Sekarang)
        okBtn.onclick = function() {
            const amount = parseInt(modalInput.value, 10);
            
            // Validasi client-side
            if (isNaN(amount) || amount <= 0) {
                alert("Jumlah top-up tidak valid. Harap masukkan angka positif.");
                modalInput.focus();
                return;
            }

            // disable tombol
            okBtn.disabled = true;
            okBtn.textContent = 'Memproses...';
            cancelBtn.disabled = true;

            // call api
            const xhr = new XMLHttpRequest();
            xhr.open('POST', '/api/topup_balance.php', true);
            xhr.setRequestHeader('Content-Type', 'application/json');
            
            xhr.onload = function() {
                // selalu enable tombol kembali, apapun hasilnya
                okBtn.disabled = false;
                okBtn.textContent = 'Top-up Sekarang';
                cancelBtn.disabled = false;
                
                let responseData = null;
                try { responseData = JSON.parse(xhr.responseText); } catch(e) {
                    console.error("Gagal mengurai respons JSON:", e);
                    alert('Gagal memproses respons server.');
                    return;
                }
                
                if (xhr.status >= 200 && xhr.status < 300 && responseData.success) {
                    alert(responseData.message + `\nSaldo baru Anda: Rp ${responseData.new_balance.toLocaleString('id-ID')}`);
                    modalOverlay.style.display = 'none';
                    window.location.reload(); // reload buat update saldo
                } else {
                    alert('Top-up GAGAL: ' + (responseData ? responseData.message : 'Error Server'));
                    modalInput.focus(); // fokus ke input lagi jika gagal
                }
            };
            
            xhr.onerror = function() {
                okBtn.disabled = false;
                okBtn.textContent = 'Top-up Sekarang';
                cancelBtn.disabled = false;
                alert('Error jaringan. Tidak dapat terhubung ke server.');
            };
            
            xhr.send(JSON.stringify({ amount: amount }));
        };

        // tombol "Batal"
        cancelBtn.onclick = function() {
            modalOverlay.style.display = 'none';
        };
        
        //  klik Overlay
        modalOverlay.onclick = function(event) {
            if (event.target === modalOverlay) {
                modalOverlay.style.display = 'none';
            }
        };
        modalOverlay.querySelector('.modal-content').onclick = function(event) {
            event.stopPropagation(); // hentikan klik di konten agar tidak menutup modal
        };
    }
</script>