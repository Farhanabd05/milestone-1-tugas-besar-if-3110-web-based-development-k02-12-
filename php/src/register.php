<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Daftar - Nimonspedia</title>
    <script src="/public/auth.js" defer></script>
    <style>
        body { font-family: sans-serif; margin: 2em; }
        .form-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 5px; }
        input[type="text"], input[type="email"], input[type="password"], textarea {
            width: 300px; padding: 8px; font-size: 1em;
        }
        #seller-fields { display: none; } 
        #error-message { color: red; }
    </style>
</head>
<body>
    <h2>Daftar Akun Baru</h2>
    <form id="register-form">
        <div class="form-group">
            <label>Saya ingin mendaftar sebagai:</label>
            <input type="radio" id="role-buyer" name="role" value="BUYER" checked>
            <label for="role-buyer">Pembeli (Buyer)</label>
            <input type="radio" id="role-seller" name="role" value="SELLER">
            <label for="role-seller">Penjual (Seller)</label>
        </div>

        <div class="form-group">
            <label for="name">Nama Lengkap:</label>
            <input type="text" id="name" name="name" required>
        </div>
        <div class="form-group">
            <label for="email">Email:</label>
            <input type="email" id="email" name="email" required>
        </div>
        <div class="form-group">
            <label for="password">Password:</label>
            <input type="password" id="password" name="password" required>
            <small>Minimal 8 karakter, 1 huruf besar, 1 huruf kecil, 1 angka, 1 simbol.</small>
        </div>
        <div class="form-group">
            <label for="confirm_password">Konfirmasi Password:</label>
            <input type="password" id="confirm_password" name="confirm_password" required>
        </div>
        <div class="form-group">
            <label for="address">Alamat:</label>
            <textarea id="address" name="address" rows="3" required></textarea>
        </div>

        <div id="seller-fields">
            <hr>
            <h4>Informasi Toko</h4>
            <div class="form-group">
                <label for="store_name">Nama Toko:</label>
                <input type="text" id="store_name" name="store_name">
            </div>
            <div class="form-group">
                <label for="store_description">Deskripsi Toko (Opsional):</label>
                <textarea id="store_description" name="store_description" rows="4"></textarea>
            </div>
        </div>

        <div id="error-message"></div>
        <button type="submit" id="submit-button">Daftar</button>
        <p>Sudah punya akun? <a href="/login.php">Login di sini</a>.</p>
    </form>
</body>
</html>