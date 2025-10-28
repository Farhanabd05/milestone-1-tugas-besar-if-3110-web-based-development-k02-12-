// /public/profile.js

document.addEventListener('DOMContentLoaded', () => {
    const profileForm = document.getElementById('profile-form');
    const profileSubmitButton = document.getElementById('profile-submit-button');
    const profileMessage = document.getElementById('profile-message');
    
    const logoutButton = document.getElementById('logout-button');

    
    function loadProfileData() {
        const xhr = new XMLHttpRequest();
        xhr.open('GET', '/api/get_profile.php', true);
        
        xhr.onload = function() {
            if (xhr.status >= 200 && xhr.status < 300) {
                try {
                    const data = JSON.parse(xhr.responseText);
                    document.getElementById('name').value = data.name || '';
                    document.getElementById('email').value = data.email || '';
                    document.getElementById('address').value = data.address || '';
                } catch (e) {
                    displayMessage(profileMessage, 'Gagal memuat data profil.', false);
                }
            } else {
                displayMessage(profileMessage, 'Gagal mengambil data profil.', false);
            }
        };
        
        xhr.onerror = function() {
            displayMessage(profileMessage, 'Error jaringan saat mengambil data.', false);
        };
        
        xhr.send();
    }
    loadProfileData();

    if (profileForm) {
        profileForm.addEventListener('submit', (e) => {

            e.preventDefault();
            setLoading(profileSubmitButton, true, 'Menyimpan...');

            const data = {
                name: document.getElementById('name').value,
                address: document.getElementById('address').value
            };
            
            const xhr = new XMLHttpRequest();
            xhr.open('POST', '/api/update_profile.php', true);
            xhr.setRequestHeader('Content-Type', 'application/json');
            
            xhr.onload = function() {
                setLoading(profileSubmitButton, false, 'Simpan Perubahan Profil');
                try {
                    const response = JSON.parse(xhr.responseText);
                    displayMessage(profileMessage, response.message, response.success);
                } catch (e) {
                    displayMessage(profileMessage, 'Gagal memproses respons server.', false);
                }
            };
            
            xhr.onerror = function() {
                setLoading(profileSubmitButton, false, 'Simpan Perubahan Profil');
                displayMessage(profileMessage, 'Error jaringan.', false);
            };

            xhr.send(JSON.stringify(data));
        });
    }

    if (logoutButton) {
        logoutButton.addEventListener('click', (e) => {
            e.preventDefault(); 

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
                            }
                        } catch (err) {
                            alert('Gagal memproses respons logout.');
                        }
                    } else {
                        alert('Gagal menghubungi server untuk logout.');
                    }
                };

                xhr.onerror = function() {
                    alert('Error jaringan saat mencoba logout.');
                };
                
                xhr.send();
            }
        });
    }

    function setLoading(button, isLoading, loadingText) {
        button.disabled = isLoading;
        if (isLoading) {
            button.textContent = loadingText;
        } else {
            if (button.id === 'profile-submit-button') button.textContent = 'Simpan Perubahan Profil';
        }
    }

    function displayMessage(element, message, isSuccess) {
        element.textContent = message;
        element.className = isSuccess ? 'message success' : 'message error';
        element.style.display = 'block';
    }
});