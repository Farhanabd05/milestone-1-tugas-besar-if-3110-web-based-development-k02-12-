// loading skeleton
function loadProducts(){
    const container = document.getElementById("product-grid");
    const skeletonCount = parseInt(document.getElementById("cardsPerPageDisplay").textContent) || 8;
    container.innerHTML = Array(skeletonCount)
        .fill('<div class="skeleton">SKELETON PLACEHOLDER</div>')
        .join('');

    const params = new URLSearchParams(window.location.search);
    fetch("component/discovery_cards.php?" + params.toString())
        .then(res=>res.text())
        .then(html=>{
            container.innerHTML=html

            const totalPages = document.getElementById("totalPages")?.value || 1;
            const currentPage = document.getElementById("currentPage")?.value || 1;

            const pageH3 = document.querySelector("form input[name='page']")?.parentElement;
            if(pageH3){
                pageH3.innerHTML=`Page
                <input type="number" name="page" min="1" max="${totalPages}" value="${currentPage}">
                of ${totalPages}`;
            }

            const pageInput = document.querySelector("input[name='page']");
            if(pageInput){
                pageInput.addEventListener("change", e=>{
                    goToPage(e.target.value);
                });
            }

            const prevBtn = document.getElementById("prevPageBtn");
            if(prevBtn) prevBtn.addEventListener("click", e=>{
                e.preventDefault();
                const current = parseInt(document.querySelector("#currentPage").value) || 1;
                goToPage(Math.max(1, current-1));
            });
            
            const nextBtn = document.getElementById("nextPageBtn");
            if(nextBtn) nextBtn.addEventListener("click", e=>{
                e.preventDefault();
                const current = parseInt(document.querySelector("#currentPage").value) || 1;
                const total = parseInt(document.querySelector("#totalPages").value) || 1;
                goToPage(Math.min(total, current+1));
            }); 
        });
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
            fetch(window.location.pathname, {
                method: 'POST',
                headers: {'Content-Type':'application/x-www-form-urlencoded'},
                body: new URLSearchParams({cardsPerPage: value})
            }).then(()=>{
                document.getElementById("cardsPerPageDisplay").textContent = value;
                goToPage(1);
            });
        });
    });
    loadProducts();
});

function submitFilterForm(){
    const searchForm = document.getElementById("searchForm");
    const query = new URLSearchParams(new FormData(searchForm)).toString();
    history.pushState(null,'','?'+query);
    goToPage(1);
}

// filter
document.getElementById("searchForm").addEventListener("submit", e=>{
    e.preventDefault();
    const query = new URLSearchParams(new FormData(e.target)).toString();
    history.pushState(null,'','?'+query);
    loadProducts();
});

// pagination
function goToPage(page){
    const total = parseInt(document.querySelector("#totalPages").value) || 1;
    page = Math.max(1, Math.min(Number(page), total));
    
    const params = new URLSearchParams(window.location.search);
    params.set('page', page);
    history.pushState(null,'','?'+params.toString());
    loadProducts();
}

window.addEventListener("popstate", loadProducts);