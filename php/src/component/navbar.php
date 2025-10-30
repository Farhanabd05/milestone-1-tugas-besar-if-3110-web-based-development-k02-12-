<link rel="stylesheet" href="/style/navbar.css">
<nav>
     <ul>
         <li class="nav-logo">
             <a href="/discovery.php">
                 <div class="logo-placeholder">N</div>
                 NimonsPedia
             </a>
         </li>
        <?php if ($userRole === 'BUYER'): ?>
            <li class="nav-cart">
                <a href="/cart.php">
                    Keranjang
                    <span id="cart-badge" style="display: <?= $cartCount > 0 ? 'inline-block' : 'none' ?>;">
                         <?= $cartCount ?>
                    </span>
                </a>
            </li>
            <li>
                <a href="order_history.php">
                    History
                </a>
            </li>
            <li>
                <div class="nav-balance">
                    <span class="balance-amount">Rp<?= number_format($balance, 0, ',', '.') ?></span>
                    <button class="topup-btn" onclick="openTopUpModal()">Top-up</button>
                </div>
            </li>
            <li><a href="/profile.php"> Profil</a></li> 
            <li><a href="#" class="btn-logout" onclick="logout()">Keluar</a></li>

 
        <?php elseif ($userRole === 'SELLER'): ?>
            <li><a href="/dashboard.php">Dashboard</a></li>
            <li><a href="/product_management.php">Produk</a></li>
            <li><a href="/order_management.php">Orders</a></li>
            <li>
                <div class="nav-balance">
                    <span>💰 Saldo:</span>
                    <span class="balance-amount">Rp<?= number_format($storeBalance, 0, ',', '.') ?></span>
                </div>
            </li>
            <li><a href="#" class="btn-logout" onclick="logout()">Keluar</a></li>

         <?php else: ?>
             <li class="nav-auth">
                 <a href="/login.php" class="btn-login">Masuk</a>
                 <a href="/register.php" class="btn-register">Daftar</a>
             </li>
         <?php endif; ?>
     </ul>
 </nav>

<div id="topup-modal-overlay" class="modal-overlay">
    <div class="modal-content">
        <h3> Top-up Saldo</h3>
        <div class="form-group">
            <label for="topup-modal-input">Masukkan Jumlah Top-up:</label>
            <input 
                type="number" 
                id="topup-modal-input" 
                placeholder="Contoh: 100000"
                min="1000"
            >
        </div>
        <div class="modal-actions">
            <button type="button" id="topup-cancel-btn">Batal</button>
            <button type="button" id="topup-ok-btn">Konfirmasi</button>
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
            if (isNaN(amount) || amount <= 1000) {
                alert("Masukkan jumlah yang valid (minimal Rp1.000)");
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
                okBtn.textContent = 'Konfirmasi';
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
                okBtn.textContent = 'Konfirmasi';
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