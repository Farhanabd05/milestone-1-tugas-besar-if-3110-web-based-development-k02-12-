document.addEventListener('DOMContentLoaded', () => {
    
    const formContainer = document.getElementById('edit-form-container');
    const loadingMessage = document.getElementById('loading-message');
    const errorMessage = document.getElementById('error-message');
    const form = document.getElementById('edit-product-form');
    const hiddenDescription = document.getElementById('description');
    const currentImage = document.getElementById('current-image');
    const productIdInput = document.getElementById('product_id');
    const productId = productIdInput.value; 

    var quill = new Quill('#editor', {
        theme: 'snow',
        placeholder: 'Masukkan deskripsi produk...'
    });

    function loadProductData() {
        if (!productId) {
            showError("Product ID tidak valid.");
            return;
        }

        const xhr = new XMLHttpRequest();
        xhr.open('GET', `/api/get_product_detail.php?product_id=${productId}`, true);
        
        xhr.onload = function() {
            loadingMessage.style.display = 'none';

            if (xhr.status >= 200 && xhr.status < 300) {
                try {
                    const data = JSON.parse(xhr.responseText);
                    
                    document.getElementById('product_name').value = data.product_name || '';
                    document.getElementById('category').value = data.category_id || '';
                    document.getElementById('price').value = data.price || '';
                    document.getElementById('stock').value = data.stock || '';
                    
                    if (data.description) {
                        quill.root.innerHTML = data.description;
                    }
                    
                    if (data.main_image_path) {
                        currentImage.src = data.main_image_path;
                        currentImage.style.display = 'block';
                    } else {
                        currentImage.style.display = 'none';
                    }

                    formContainer.style.display = 'block';

                } catch (e) {
                    showError('Gagal memproses data produk dari server.');
                    console.error("JSON Parse Error:", e);
                    console.error("Response Text:", xhr.responseText);
                }
            } else {
                let apiError = 'Gagal mengambil data produk.';
                try {
                    const errData = JSON.parse(xhr.responseText);
                    apiError = errData.message || apiError;
                } catch(e){}
                showError(apiError + ` (Status: ${xhr.status})`);
            }
        };
        
        xhr.onerror = function() {
            loadingMessage.style.display = 'none';
            showError('Error jaringan saat mengambil data produk.');
        };
        
        xhr.send();
    }
    
    loadProductData();

    if (form) {
        form.addEventListener('submit', (e) => {
            const quillContent = quill.root.innerHTML;
            hiddenDescription.value = quillContent;
        });
    }

    function showError(message) {
        errorMessage.textContent = message;
        errorMessage.style.display = 'block';
        loadingMessage.style.display = 'none';
        formContainer.style.display = 'none'; 
    }
});