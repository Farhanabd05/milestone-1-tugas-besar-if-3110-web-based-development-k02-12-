document.addEventListener('DOMContentLoaded', () => {
    const registerForm = document.getElementById('register-form');

    if (registerForm){
        const sellerFields = document.getElementById('seller-fields');
        document.querySelectorAll('input[name="role"]').forEach(radio => {
            radio.addEventListener('change', (e) => {
                if (e.target.value === 'SELLER'){
                    sellerFields.style.display = 'block';
                }
                else{
                    sellerFields.style.display = 'none';
                }
            });
        });

        registerForm.addEventListener('submit', (e) => {
            e.preventDefault(); // ajaxnya biar ga reload trus
            const formData = new FormData(registerForm);
            const data = Object.fromEntries(formData.entries());

            if (data.password !== data.confirm_password) {
                displayError('Password dan konfirmasi password tidak cocok.');
                return;
            }
            if (data.role === 'SELLER' && !data.store_name) {
                displayError('Nama toko wajib diisi untuk Seller.');
                return;
            }

            setLoading(true);

            const xhr = new XMLHttpRequest();
            xhr.open('POST', '/api/register.php', true);
            xhr.setRequestHeader('Content-Type', 'application/json');
        
            xhr.onload = function() {
                setLoading(false);
                try {
                    const response = JSON.parse(xhr.responseText);
                    if (xhr.status >= 200 && xhr.status < 300 && response.success) {
                        alert(response.message); 
                        if (response.role === 'SELLER') {
                            window.location.href = '/login.php'; 
                        } else {
                            window.location.href = '/'; 
                        }
                    } else {
                        displayError(response.message || 'Terjadi kesalahan.');
                    }
                } catch (err) {
                    displayError('Gagal memproses respons server.');
                }
            };
            xhr.onerror = function() {
                setLoading(false);
                displayError('Tidak dapat terhubung ke server.');
            };

            xhr.send(JSON.stringify(data));
        });
    }

    const loginForm = document.getElementById('login-form');
    if (loginForm) {
        loginForm.addEventListener('submit', (e) => {
            e.preventDefault(); 
            
            const formData = new FormData(loginForm);
            const data = Object.fromEntries(formData.entries());
            setLoading(true); 
            const xhr = new XMLHttpRequest();
            xhr.open('POST', '/api/login.php', true);
            xhr.setRequestHeader('Content-Type', 'application/json');
            xhr.onload = function() {
                setLoading(false);
                 try {
                    const response = JSON.parse(xhr.responseText);
                    if (xhr.status >= 200 && xhr.status < 300 && response.success) {
                        alert(response.message);
                        if (response.role === 'SELLER') {
                            window.location.href = '/dashboard.php';
                        } else {
                            window.location.href = '/discovery.php'; 
                        }
                    } else {
                        displayError(response.message || 'Terjadi kesalahan.');
                    }
                } catch (err) {
                    displayError('Gagal memproses respons server.');
                }
            };
            
            xhr.onerror = function() {
                setLoading(false);
                displayError('Tidak dapat terhubung ke server.');
            };

            xhr.send(JSON.stringify(data));
        });
    }

    function displayError(message) {
        const errorDiv = document.getElementById('error-message');
        if (errorDiv) {
            errorDiv.textContent = message;
        }
    }

    function setLoading(isLoading) {
        const submitButton = document.getElementById('submit-button');
        if (submitButton) {
            submitButton.disabled = isLoading;
            submitButton.textContent = isLoading ? 'Memproses...' : (loginForm ? 'Login' : 'Daftar');
        }
        if (isLoading) displayError('');
    }

});