// /public/add_product.js

document.addEventListener('DOMContentLoaded', () => {
    
    var quill = new Quill('#editor', {
        theme: 'snow', 
        placeholder: 'Masukkan deskripsi produk Anda di sini...'
    });
    const form = document.getElementById('add-product-form');
    const hiddenDescription = document.getElementById('description');

    if (form) {
        form.addEventListener('submit', (e) => {
            const quillContent = quill.root.innerHTML;
            hiddenDescription.value = quillContent;
        });
    }
});