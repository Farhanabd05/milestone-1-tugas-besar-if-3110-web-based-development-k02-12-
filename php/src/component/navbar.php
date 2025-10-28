<nav>
    <ul>
        <li><a href="/discovery.php">LOGO</a></li>
        
        <?php if ($_SESSION['role'] === 'buyer'): ?>
            <li><a href="/todo.php">Cart counter: <?= $cartCount?></a></li>
            <li><a href="/todo.php">Balance: Rp<?= number_format($balance, 0, ',', '.') ?></a></li>
            <li><a href="/todo.php">Profile</a></li>

        <!-- Guest -->
        <?php else: ?>
            <li><a href="/login.php">Login</a></li>
            <li><a href="/register.php">Daftar</a></li>
        <?php endif; ?>
    </ul>
</nav>