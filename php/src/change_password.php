<?php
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
    <title>Ubah Password</title>
    <script src="/public/change_password.js" defer></script>
    <style>
      
        body { font-family: sans-serif; margin: 2em; }
        .form-container { 
            border: 1px solid #ccc; 
            padding: 20px; 
            margin-bottom: 20px; 
            border-radius: 8px;
            width: 400px;
        }
        .form-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 5px; font-weight: bold; }
        input[type="password"] {
            width: 350px; padding: 8px; font-size: 1em;
        }
        .message { padding: 10px; border-radius: 5px; margin-top: 10px; }
        .success { background-color: #d4edda; color: #155724; }
        .error { background-color: #f8d7da; color: #721c24; }
    </style>
</head>
<body>
    
    <p><a href="/profile.php">&larr; Kembali ke Profil</a></p>
    
    <h1>Ubah Password Anda</h1>

    <div class="form-container">
        <form id="password-form">
            <div class="form-group">
                <label for="old_password">Password Lama:</label>
                <input type="password" id="old_password" name="old_password" required>
            </div>
            <div class="form-group">
                <label for="new_password">Password Baru:</label>
                <input type="password" id="new_password" name="new_password" required>
                <small>Minimal 8 karakter, 1 huruf besar, 1 kecil, 1 angka, 1 simbol.</small>
            </div>
            <div class="form-group">
                <label for="confirm_new_password">Konfirmasi Password Baru:</label>
                <input type="password" id="confirm_new_password" name="confirm_new_password" required>
            </div>
            <button type="submit" id="password-submit-button">Ubah Password</button>
            <div id="password-message" class="message" style="display: none;"></div>
        </form>
    </div>

</body>
</html>