<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Nimonspedia</title>
    <script src="/public/auth.js" defer></script>
    <style>
        body { font-family: sans-serif; margin: 2em; }
        .form-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 5px; }
        input[type="email"], input[type="password"] {
            width: 300px; padding: 8px; font-size: 1em;
        }
        #error-message { color: red; }
    </style>
</head>
<body>
    <h2>Login Nimonspedia</h2>
    <form id="login-form">
        <div class="form-group">
            <label for="email">Email:</label>
            <input type="email" id="email" name="email" required>
        </div>
        <div class="form-group">
            <label for="password">Password:</label>
            <input type="password" id="password" name="password" required>
        </div>
        
        <div id="error-message"></div>
        <button type="submit" id="submit-button">Login</button>
        <p>Belum punya akun? <a href="/register.php">Daftar di sini</a>.</p>
    </form>
</body>
</html>