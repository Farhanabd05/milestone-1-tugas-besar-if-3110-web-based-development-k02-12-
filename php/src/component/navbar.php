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
                    Saldo: Rp<?= number_format($balance, 0, ',', '.') ?>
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
        const amountStr = prompt("Masukkan jumlah top-up (angka saja):");
        if (amountStr === null) return; 
        const amount = parseInt(amountStr, 10); 
        if (isNaN(amount) || amount <= 0) {
            alert("Jumlah top-up tidak valid."); return;
        }
        
        const xhr = new XMLHttpRequest();
        xhr.open('POST', '/api/topup_balance.php', true);
        xhr.setRequestHeader('Content-Type', 'application/json');
        xhr.onload = function() {
             let responseData = null;
            try { responseData = JSON.parse(xhr.responseText); } catch(e) {
                console.error("Gagal mengurai respons JSON:", e);
            }
            if (xhr.status >= 200 && xhr.status < 300 && responseData.success) {
                 alert(responseData.message  `\nSaldo baru Anda: Rp ${responseData.new_balance.toLocaleString('id-ID')}`);
                 window.location.reload();
            } else {alert('Top-up GAGAL: '  (responseData ? responseData.message : 'Error Server')); }
        };
        xhr.onerror = function() {alert('Error jaringan.'); };
        xhr.send(JSON.stringify({ amount: amount }));
    }
</script>