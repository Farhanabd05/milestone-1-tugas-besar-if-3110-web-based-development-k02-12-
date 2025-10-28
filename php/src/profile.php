<?php
// /php/src/profile.php
session_start();
if (!isset($_SESSION['user_id'])) {
    header('Location: /login.php');
    exit;
}
?>

<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Profil Saya</title>
    <script src="/public/profile.js" defer></script>
    <style>
        body { font-family: sans-serif; margin: 2em; }
        .form-container { 
            border: 1px solid #ccc; 
            padding: 20px; 
            margin-bottom: 20px; 
            border-radius: 8px;
        }
        .form-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 5px; font-weight: bold; }
        input[type="text"], input[type="email"], textarea {
            width: 350px; padding: 8px; font-size: 1em;
        }
        input[readonly] { background-color: #eee; }
        .message { padding: 10px; border-radius: 5px; margin-top: 10px; }
        .success { background-color: #d4edda; color: #155724; }
        .error { background-color: #f8d7da; color: #721c24; }
        
        /* Style untuk tombol logout */
        #logout-button {
            background-color: #dc3545;
            color: white;
            border: none;
            padding: 10px 15px;
            font-size: 1em;
            cursor: pointer;
            border-radius: 5px;
            margin-top: 20px;
        }
        #logout-button:hover {
            background-color: #c82333;
        }
    </style>
</head>
<body>
    <h1>Profil Saya</h1>
    <p>Kelola informasi akun Anda.</p>

    <div class="form-container">
        <h2>Informasi Profil</h2>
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
            <button type="submit" id="profile-submit-button">Simpan Perubahan Profil</button>
            <div id="profile-message" class="message" style="display: none;"></div>
        </form>
    </div>

    <div class="form-container">
        <h2>Keamanan Akun</h2>
        <p>Ubah password Anda secara berkala untuk menjaga keamanan akun.</p>
        <a href="/change_password.php">Buka Halaman Ubah Password</a>
    </div>

    <hr>
    <button type="button" id="logout-button">Logout</button>

</body>
</html>