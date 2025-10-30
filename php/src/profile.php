<?php
session_start();
if (!isset($_SESSION['user_id'])) {
    header('Location: /login.php');
    exit;
}
$is_seller = ($_SESSION['role'] === 'SELLER');
?>

<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Profil Saya</title>
    <script src="/public/profile.js" defer></script>
    <link href="https://cdn.quilljs.com/1.3.6/quill.snow.css" rel="stylesheet">
    <style>
        body { font-family: sans-serif; margin: 2em; }
        .form-container { border: 1px solid #ccc; padding: 20px; margin-bottom: 20px; border-radius: 8px; }
        .form-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 5px; font-weight: bold; }
        input[type="text"], input[type="email"], textarea, input[type="file"] {
            width: 95%; padding: 10px; font-size: 1em; border: 1px solid #ddd;
        }
        input[readonly] { background-color: #eee; }
        .message { padding: 10px; border-radius: 5px; margin-top: 10px; }
        .success { background-color: #d4edda; color: #155724; }
        .error { background-color: #f8d7da; color: #721c24; }
        #logout-button { background-color: #dc3545; color: white; border: none; padding: 10px 15px; font-size: 1em; cursor: pointer; border-radius: 5px; margin-top: 20px; }
        #logout-button:hover { background-color: #c82333; }
        #store-description-editor { height: 150px; }
        #current-logo { max-width: 100px; display: block; margin-top: 10px; }
    </style>
</head>
<body>
    <h1>Profil Saya</h1>
    <p>Kelola informasi akun Anda.</p>

    <div class="form-container">
        <h2>Informasi Akun</h2>
        <form id="profile-form">
            <div class="form-group">
                <label for="name">Nama Lengkap:</label>
                <input type="text" id="name" name="name" required>
            </div>
            <div class="form-group">
                <label for="email">Email:</label>
                <input type="email" id="email" name="email" readonly>
            </div>
            <div class="form-group">
                <label for="address">Alamat:</label>
                <textarea id="address" name="address" rows="3" required></textarea>
            </div>
            <button type="submit" id="profile-submit-button">Simpan Perubahan Akun</button>
            <div id="profile-message" class="message" style="display: none;"></div>
        </form>
    </div>

    <?php if ($is_seller): ?>
    <div class="form-container">
        <h2>Informasi Toko</h2>
        <form id="store-profile-form" action="/api/update_store_profile.php" method="POST" enctype="multipart/form-data">
            <div class="form-group">
                <label for="store_name">Nama Toko:</label>
                <input type="text" id="store_name" name="store_name" required maxlength="100">
            </div>
            <div class="form-group">
                <label>Deskripsi Toko:</label>
                <div id="store-description-editor"></div>
                <input type="hidden" name="store_description" id="store_description">
            </div>
             <div class="form-group">
                <label>Logo Toko Saat Ini:</label>
                <img id="current-logo" src="" alt="Logo Toko Saat Ini" style="display: none;">
                <small>Kosongkan input file di bawah jika tidak ingin mengganti logo.</small>
            </div>
            <div class="form-group">
                <label for="store_logo">Ganti Logo Toko (Opsional):</label>
                <input type="file" id="store_logo" name="store_logo" accept="image/jpeg, image/png, image/webp">
                <small>Max 2MB. Tipe: JPG, PNG, WEBP.</small>
            </div>
            <button type="submit" id="store-profile-submit-button">Simpan Perubahan Toko</button>
            <?php if (isset($_GET['store_update_status'])): ?>
                <div class="message <?php echo $_GET['store_update_status'] === 'success' ? 'success' : 'error'; ?>">
                    <?php echo htmlspecialchars($_GET['store_update_message']); ?>
                </div>
            <?php endif; ?>
        </form>
    </div>
    <?php endif; ?>

    <div class="form-container">
        <h2>Keamanan Akun</h2>
        <p>Ubah password Anda secara berkala untuk menjaga keamanan akun.</p>
        <a href="/change_password.php">Buka Halaman Ubah Password</a>
    </div>

    <hr>
    <button type="button" id="logout-button">Logout</button>

    <?php if ($is_seller): ?>
    <script src="https://cdn.quilljs.com/1.3.6/quill.min.js"></script>
    <?php endif; ?>
</body>
</html>