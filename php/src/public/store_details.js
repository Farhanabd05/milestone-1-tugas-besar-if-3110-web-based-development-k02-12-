// show skeleton
function showSkeletons(){
    const container = document.getElementById("product-grid");
    const count = parseInt(document.getElementById("cardsPerPageDisplay").textContent) || 8;
    container.innerHTML = Array(count)
    .fill('<div class="skeleton-card">SKELETON PLACEHOLDER</div>')
    .join('');
}

function loadStore(){
    const params = new URLSearchParams(window.location.search);
    const storeId = params.get("store_id");
    const xhr = new XMLHttpRequest();
    xhr.open("GET", `api/get_store_info.php?store_id=${storeId}`, true);
    xhr.onload = function() {
        if (xhr.status >= 200 && xhr.status < 400) {
            const data = JSON.parse(xhr.responseText);
            const container = document.getElementById("storeInfo");
            const store = data.store;
            container.innerHTML = `
                <img src="${store.store_logo_path}" alt="product image" width="150">
                <h3>${store.store_name}</h3>
                <p>${store.store_description}</p>
            `;
        } else {
            console.error("Gagal memuat info toko");
        }
    };
    xhr.onerror = function() {
        console.error("Error koneksi");
    };
    xhr.send();
}

// loading skeleton
function loadProducts(){
    showSkeletons(); // show this while we wait to fetch
    loadStore();
    const params = new URLSearchParams(window.location.search);

    const xhr = new XMLHttpRequest();
    xhr.open("GET", "component/store_details_cards.php?" + params.toString(), true);
    
    xhr.onload = function() {
        if (xhr.status >= 200 && xhr.status < 400) {
            const html = xhr.responseText;
            const container = document.getElementById("product-grid");
            container.innerHTML=html

            const totalPages = parseInt(document.getElementById("totalPages")?.value || 1);
            const currentPage = parseInt(document.getElementById("currentPage")?.value || 1);
            document.getElementById("paginationText").innerHTML = `
            Page 
            <input
            type="number"
            name="page"
            min="1"
            max="${totalPages}"
            value="${currentPage}"
            >
            of  
            ${totalPages}
            `;

            // untuk kategori
            const catInput = document.getElementById("categoriesJSON"); // dari php template cards product
            if(catInput){
                const categories = JSON.parse(catInput.value || "[]");
                const selected = new URLSearchParams(window.location.search).getAll("categories[]");
                const fieldset = document.getElementById("categoryFieldset");
                fieldset.innerHTML = "<legend>Kategori</legend>";
                categories.forEach(cat=>{
                    const checked = selected.includes(String(cat.category_id)) ? "checked" : "";
                    fieldset.innerHTML += `
                        <label>
                            <input
                                type="checkbox"
                                name="categories[]"
                                value="${cat.category_id}"
                                ${checked}
                            >
                            ${cat.name}
                        </label>
                    `;
                })
            }

            // handling untuk paginasi
            const pageInput = document.querySelector("input[name='page']");
            if(pageInput){
                pageInput.addEventListener("change", e=>{
                    goToPage(e.target.value);
                });
            }

            document.getElementById("prevPageBtn").onclick = e=>{
                e.preventDefault();
                goToPage(currentPage-1);
            };
            document.getElementById("nextPageBtn").onclick = e=>{
                e.preventDefault();
                goToPage(currentPage+1);
            };
        } else {
            console.error("Gagal memuat produk");
        }
    };
    xhr.onerror = function() {
        console.error("Error koneksi");
    };
    xhr.send();
}

// debouncing
document.addEventListener("DOMContentLoaded", () =>{
    const searchInput = document.getElementById("searchInput");
    const searchForm = document.getElementById("searchForm");
    let debounceTimer;

    if(!searchInput || !searchForm) return;

    searchInput.addEventListener("input", () => {
        clearTimeout(debounceTimer);
        debounceTimer = setTimeout(() => {
            submitFilterForm();
        }, 500);
    })

    searchForm.addEventListener("submit", e=>{
        e.preventDefault();
        submitFilterForm();
    });

    // button cardsPerPage
    document.querySelectorAll("#cardsPerPageButtons button").forEach(btn=>{
        btn.addEventListener("click", e=>{
            const value = e.target.value;
            const xhr = new XMLHttpRequest();
            xhr.open("POST", window.location.pathname + window.location.search, true);
            
            xhr.setRequestHeader('Content-Type','application/x-www-form-urlencoded');

            xhr.onload = function() {
                if (xhr.status >= 200 && xhr.status < 400) {
                    document.getElementById("cardsPerPageDisplay").textContent = value;
                    goToPage(1);
                } else {
                    console.error("Gagal update cardsPerPage");
                }
            };
            
            xhr.onerror = function() {
                console.error("Error koneksi");
            };
            const bodyParams = new URLSearchParams({cardsPerPage: value});
            xhr.send(bodyParams.toString());
        });
    });
    window.addEventListener("popstate", loadProducts);
    loadProducts();
});

function submitFilterForm(){
    const searchForm = document.getElementById("searchForm");
    const currentParams = new URLSearchParams(window.location.search);
    const formParams = new URLSearchParams(new FormData(searchForm));

    formParams.set('store_id', currentParams.get('store_id'));

    const query = formParams.toString();
    history.pushState(null,'','?'+query);
    goToPage(1);
}

// filter
// document.getElementById("searchForm").addEventListener("submit", e=>{
//     e.preventDefault();
//     const query = new URLSearchParams(new FormData(e.target)).toString();
//     history.pushState(null,'','?'+query);
//     loadProducts();
// });

// pagination
function goToPage(page){
    const total = parseInt(document.getElementById("totalPages")?.value) || 1;
    page = Math.max(1, Math.min(Number(page), total));

    const params = new URLSearchParams(window.location.search);
    params.set('page', page);
    history.pushState(null,'','?'+params.toString());
    loadProducts();
}