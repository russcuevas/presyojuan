/* =====================================================
   PresyoJuan — App Logic (app.js)
   Shared across all pages
   ===================================================== */

// ── Global State ──
let xmlData = null;
let productsData = [];
let vendorsData = [];
let budgetList = JSON.parse(localStorage.getItem('pj_budget') || '[]');
const vendorNames = ['Palengke Central', 'Tindahan ni Aling Nena', 'SM Supermarket', 'Puregold Batangas', 'Sari-Sari Store ni Mang Juan'];
const vendorIcons = ['🏪', '🏠', '🏬', '🛒', '🏡'];

// ── Load Data & Check Auth on page load ──
document.addEventListener('DOMContentLoaded', () => {
  checkAuth();
  fetch('functions/data.php')
    .then(r => r.text())
    .then(text => {
      const parser = new DOMParser();
      xmlData = parser.parseFromString(text, 'text/xml');
      parseData();
      // Auto-detect which page we're on and init accordingly
      if (document.getElementById('statsGrid')) initDashboard();
      if (document.getElementById('categoryFilter')) initCompare();

      if (document.getElementById('budgetProduct')) initBudgetForm();
      if (document.getElementById('budgetTable')) renderBudget();
      if (document.getElementById('searchInput')) searchProducts();
    })
    .catch(e => console.error('XML load error:', e));

  // Budget limit listener
  const bl = document.getElementById('budgetLimit');
  if (bl) bl.addEventListener('input', renderBudget);
});

// ── Parse XML into JS objects ──
function parseData() {
  const prods = xmlData.querySelectorAll('product');
  productsData = Array.from(prods).map(p => {
    // Filter out non-numbers and ensure we have actual numbers
    const prices = Array.from(p.querySelectorAll('price'))
      .map(pr => parseFloat(pr.textContent))
      .filter(n => !isNaN(n));

    return {
      id: p.getAttribute('id'),
      name: p.querySelector('name').textContent,
      category: p.getAttribute('category'),
      unit: p.querySelector('unit').textContent,
      prices: prices.length ? prices : [0, 0, 0, 0, 0] // Fallback to zero if no prices
    };
  });
  const vends = xmlData.querySelectorAll('vendors vendor');
  vendorsData = Array.from(vends).map(v => ({
    id: v.getAttribute('id'),
    name: v.querySelector('name').textContent,
    location: v.querySelector('location').textContent,
    contact: v.querySelector('contact').textContent,
    rating: parseFloat(v.querySelector('rating').textContent)
  }));
}

// ── Role-Based Access Control (RBAC) ──
function checkAuth() {
  fetch('auth/session.php')
    .then(r => r.json())
    .then(user => {
      const currentPage = window.location.pathname.split('/').pop() || 'index.html';

      // 1. Redirect to login if not logged in
      const publicPages = ['login.php', 'register.php', 'home.html'];
      if (!user.loggedIn && !publicPages.includes(currentPage)) {
        window.location.href = 'home.html';
        return;
      }

      // 2. Adjust Navigation based on role
      const navLinks = document.getElementById('navLinks');
      if (navLinks) {
        const links = navLinks.querySelectorAll('a');
        links.forEach(link => {
          const section = link.getAttribute('data-section');

          if (user.role === 'admin') {
            // Admin: Hide Budget
            if (section === 'budget') link.parentElement.style.display = 'none';
          } else if (user.role === 'guest') {
            // Guest: Show ONLY Budget and Dashboard/Search/Vendors (optional, but following user request)
            // User said: "in guest it must show budget for guest"
            const allowedForGuest = ['dashboard', 'budget', 'search', 'vendors'];
            if (!allowedForGuest.includes(section)) {
              link.parentElement.style.display = 'none';
            }
          }
        });

        // Add Logout button
        const logoutLi = document.createElement('li');
        logoutLi.innerHTML = `<a href="auth/logout.php" style="color:var(--accent)">🚪 Logout (${user.role})</a>`;
        navLinks.appendChild(logoutLi);
      }
    });
}

// ── Navigation (hamburger for mobile) ──
function toggleNav() {
  document.getElementById('navLinks').classList.toggle('open');
}

// ── Toast ──
function showToast(msg) {
  const t = document.getElementById('toast');
  t.textContent = msg;
  t.classList.add('show');
  setTimeout(() => t.classList.remove('show'), 3000);
}

// ── Format ──
const fmt = n => '₱' + parseFloat(n).toFixed(2).replace(/\B(?=(\d{3})+(?!\d))/g, ',');

// ══════════════════════════════════════
// DASHBOARD
// ══════════════════════════════════════
function initDashboard() {
  const cats = productsData.length ? [...new Set(productsData.map(p => p.category))] : [];
  const allPrices = productsData.flatMap(p => p.prices).filter(n => !isNaN(n) && n > 0);
  const avgPrice = allPrices.length ? (allPrices.reduce((a, b) => a + b, 0) / allPrices.length) : 0;

  document.getElementById('statsGrid').innerHTML = `
    <div class="stat-card amber"><div class="stat-icon">📦</div><div class="stat-value">${productsData.length || 0}</div><div class="stat-label">Total Products</div></div>
    <div class="stat-card green"><div class="stat-icon">🏪</div><div class="stat-value">${vendorsData.length || 0}</div><div class="stat-label">Vendors</div></div>
    <div class="stat-card blue"><div class="stat-icon">📂</div><div class="stat-value">${cats.length || 0}</div><div class="stat-label">Categories</div></div>
    <div class="stat-card purple"><div class="stat-icon">💰</div><div class="stat-value">${fmt(avgPrice)}</div><div class="stat-label">Avg Price</div></div>
  `;

  const tbody = document.getElementById('dashboardTable');
  tbody.innerHTML = productsData.length === 0
    ? '<tr><td colspan="8" style="text-align:center;padding:3rem;color:var(--text-muted)">No data found in database. Go to Import/Export to load XML.</td></tr>'
    : productsData.map((p, i) => {
      const mn = Math.min(...p.prices), mx = Math.max(...p.prices);
      const avg = (p.prices.reduce((a, b) => a + b, 0) / p.prices.length);
      const bestIdx = p.prices.indexOf(mn);
      return `<tr>
      <td>${i + 1}</td><td>${p.name}</td><td>${p.category}</td><td>${p.unit}</td>
      <td><span class="price-cheapest">${fmt(mn)}</span></td>
      <td><span class="price-expensive">${fmt(mx)}</span></td>
      <td>${fmt(avg)}</td><td>${vendorNames[bestIdx]}</td>
    </tr>`;
    }).join('');
}

// ══════════════════════════════════════
// COMPARE PRICES
// ══════════════════════════════════════
function initCompare() {
  const cats = ['All', ...new Set(productsData.map(p => p.category))];
  document.getElementById('categoryFilter').innerHTML = cats.map((c, i) =>
    `<button class="filter-btn ${i === 0 ? 'active' : ''}" onclick="filterCompare('${c}',this)">${c}</button>`
  ).join('');
  renderCompare('All');
}
function filterCompare(cat, btn) {
  document.querySelectorAll('#categoryFilter .filter-btn').forEach(b => b.classList.remove('active'));
  if (btn) btn.classList.add('active');
  renderCompare(cat);
}
function renderCompare(cat) {
  const filtered = cat === 'All' ? productsData : productsData.filter(p => p.category === cat);
  document.getElementById('compareTable').innerHTML = filtered.map(p => {
    const mn = Math.min(...p.prices);
    const cells = p.prices.map(pr =>
      `<td class="${pr === mn ? 'price-cheapest' : pr === Math.max(...p.prices) ? 'price-expensive' : ''}">${fmt(pr)}</td>`
    ).join('');
    return `<tr><td>${p.name}</td><td>${p.unit}</td>${cells}</tr>`;
  }).join('');
}

// ══════════════════════════════════════
// VENDORS
// ══════════════════════════════════════


// ══════════════════════════════════════
// BUDGET TRACKER
// ══════════════════════════════════════
function initBudgetForm() {
  const prodSelect = document.getElementById('budgetProduct');
  productsData.forEach(p => {
    const opt = document.createElement('option');
    opt.value = p.id; opt.textContent = `${p.name} (${p.unit})`;
    prodSelect.appendChild(opt);
  });
  const vendSelect = document.getElementById('budgetVendor');
  vendorsData.forEach((v, i) => {
    const opt = document.createElement('option');
    opt.value = i; opt.textContent = v.name;
    vendSelect.appendChild(opt);
  });
  prodSelect.addEventListener('change', updateBudgetPrice);
  vendSelect.addEventListener('change', updateBudgetPrice);
}
function updateBudgetPrice() {
  const pid = document.getElementById('budgetProduct').value;
  const vid = document.getElementById('budgetVendor').value;
  if (pid && vid !== '') {
    const prod = productsData.find(p => p.id === pid);
    if (prod) document.getElementById('budgetPrice').value = prod.prices[parseInt(vid)];
  }
}
async function addBudgetItem() {
  const pid = document.getElementById('budgetProduct').value;
  const vid = document.getElementById('budgetVendor').value;
  const qty = parseInt(document.getElementById('budgetQty').value) || 1;
  if (!pid || vid === '') { showToast('⚠️ Select a product and vendor'); return; }

  const prod = productsData.find(p => p.id === pid);
  const price = prod.prices[parseInt(vid)];

  const budgetItem = {
    item_name: prod.name,
    category: prod.category,
    quantity: qty,
    unit_price: price
  };

  try {
    const res = await fetch('functions/save_budget.php', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(budgetItem)
    });
    const data = await res.json();
    if (data.success) {
      showToast('✅ Added to database budget!');
      renderBudget();
    }
  } catch (err) { console.error(err); }
}
async function removeBudgetItem(id) {
  await fetch('functions/remove_budget.php', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ id })
  });
  renderBudget();
}
function clearBudget() {
  showToast('⚠️ Manual clearing disabled. Delete items individually.');
}
function saveBudget() { localStorage.setItem('pj_budget', JSON.stringify(budgetList)); }
async function renderBudget() {
  const res = await fetch('functions/get_budget.php');
  const items = await res.json();

  const total = items.reduce((a, b) => a + b.total, 0);
  const limit = parseFloat(document.getElementById('budgetLimit').value) || 0;

  const totalEl = document.getElementById('budgetTotal');
  if (totalEl) totalEl.textContent = fmt(total);

  const itemsEl = document.getElementById('budgetItems');
  if (itemsEl) itemsEl.textContent = items.length;

  const avgEl = document.getElementById('budgetAvg');
  if (avgEl) avgEl.textContent = items.length ? fmt(total / items.length) : '₱0.00';

  const rem = limit - total;
  const remEl = document.getElementById('budgetRemaining');
  if (remEl) {
    remEl.textContent = fmt(rem);
    remEl.style.color = rem < 0 ? 'var(--red)' : 'var(--green)';
  }

  const table = document.getElementById('budgetTable');
  if (table) {
    table.innerHTML = items.length === 0
      ? '<tr><td colspan="7" style="text-align:center;color:var(--text-muted);padding:2rem">No items yet. Add products above.</td></tr>'
      : items.map((item, i) =>
        `<tr><td>${i + 1}</td><td>${item.name}</td><td>${item.category}</td><td>${item.quantity}</td><td>${fmt(item.price)}</td><td><strong>${fmt(item.total)}</strong></td>
         <td><button class="btn btn-danger btn-sm" onclick="removeBudgetItem(${item.id})">✕</button></td></tr>`
      ).join('');
  }
}

// ══════════════════════════════════════
// SEARCH
// ══════════════════════════════════════
function searchProducts() {
  const q = (document.getElementById('searchInput').value || '').toLowerCase();
  const cat = document.getElementById('searchCategory').value;
  const maxP = parseFloat(document.getElementById('searchMaxPrice').value) || Infinity;
  const sort = document.getElementById('searchSort').value;

  const sel = document.getElementById('searchCategory');
  if (sel.options.length <= 1 && productsData.length) {
    [...new Set(productsData.map(p => p.category))].forEach(c => {
      const o = document.createElement('option'); o.value = c; o.textContent = c; sel.appendChild(o);
    });
  }

  let results = productsData.filter(p => {
    const mn = Math.min(...p.prices);
    return (p.name.toLowerCase().includes(q) || p.category.toLowerCase().includes(q))
      && (!cat || p.category === cat) && mn <= maxP;
  });

  if (sort === 'name') results.sort((a, b) => a.name.localeCompare(b.name));
  else if (sort === 'price-asc') results.sort((a, b) => Math.min(...a.prices) - Math.min(...b.prices));
  else results.sort((a, b) => Math.min(...b.prices) - Math.min(...a.prices));

  document.getElementById('searchCount').textContent = results.length + ' found';
  document.getElementById('searchTable').innerHTML = results.length === 0
    ? '<tr><td colspan="6" style="text-align:center;color:var(--text-muted);padding:2rem">No results found</td></tr>'
    : results.map(p => {
      const mn = Math.min(...p.prices), mx = Math.max(...p.prices);
      const bestIdx = p.prices.indexOf(mn);
      return `<tr><td>${p.name}</td><td>${p.category}</td><td>${p.unit}</td>
        <td><span class="price-cheapest">${fmt(mn)}</span></td><td>${fmt(mx)}</td><td>${vendorNames[bestIdx]}</td></tr>`;
    }).join('');
}

// ══════════════════════════════════════
// REPORTS
// ══════════════════════════════════════
function printReport(type) {
  const preview = document.getElementById('reportPreview');
  const title = document.getElementById('reportTitle');
  const content = document.getElementById('reportContent');
  preview.style.display = 'block';

  if (type === 'full') {
    title.textContent = '📄 Full Price List Report';
    content.innerHTML = `<div class="table-wrapper"><table><thead><tr>
      <th>#</th><th>Product</th><th>Category</th><th>Unit</th>
      <th>Palengke</th><th>Aling Nena</th><th>SM</th><th>Puregold</th><th>Mang Juan</th>
    </tr></thead><tbody>${productsData.map((p, i) => {
      const mn = Math.min(...p.prices);
      return `<tr><td>${i + 1}</td><td>${p.name}</td><td>${p.category}</td><td>${p.unit}</td>
        ${p.prices.map(pr => `<td class="${pr === mn ? 'price-cheapest' : ''}">${fmt(pr)}</td>`).join('')}</tr>`;
    }).join('')}</tbody></table></div>`;
  } else if (type === 'cheapest') {
    title.textContent = '💚 Cheapest Picks Report';
    content.innerHTML = `<div class="table-wrapper"><table><thead><tr>
      <th>#</th><th>Product</th><th>Category</th><th>Best Price</th><th>Best Vendor</th><th>Savings vs Max</th>
    </tr></thead><tbody>${productsData.map((p, i) => {
      const mn = Math.min(...p.prices), mx = Math.max(...p.prices);
      return `<tr><td>${i + 1}</td><td>${p.name}</td><td>${p.category}</td>
        <td class="price-cheapest">${fmt(mn)}</td><td>${vendorNames[p.prices.indexOf(mn)]}</td>
        <td style="color:var(--green)">${fmt(mx - mn)}</td></tr>`;
    }).join('')}</tbody></table></div>`;
  } else if (type === 'budget') {
    title.textContent = '💰 Budget Report';
    const total = budgetList.reduce((a, b) => a + b.total, 0);
    content.innerHTML = budgetList.length === 0 ? '<p style="padding:1rem;color:var(--text-muted)">No budget items. Add items in the Budget section first.</p>'
      : `<div class="table-wrapper"><table><thead><tr><th>#</th><th>Product</th><th>Vendor</th><th>Qty</th><th>Price</th><th>Total</th></tr></thead><tbody>
        ${budgetList.map((b, i) => `<tr><td>${i + 1}</td><td>${b.name}</td><td>${b.vendor}</td><td>${b.qty}</td><td>${fmt(b.price)}</td><td><strong>${fmt(b.total)}</strong></td></tr>`).join('')}
        <tr style="background:var(--bg-secondary)"><td colspan="5" style="text-align:right"><strong>GRAND TOTAL</strong></td><td><strong>${fmt(total)}</strong></td></tr>
        </tbody></table></div>`;
  }

  preview.scrollIntoView({ behavior: 'smooth' });
}

// ══════════════════════════════════════
// IMPORT / EXPORT
// ══════════════════════════════════════
function exportXML() {
  fetch('functions/data.php').then(r => r.text()).then(text => {
    const blob = new Blob([text], { type: 'application/xml' });
    const a = document.createElement('a');
    a.href = URL.createObjectURL(blob); a.download = 'presyojuan_data.xml'; a.click();
    showToast('✅ XML exported successfully');
  });
}
function exportCSV() {
  let csv = 'Product,Category,Unit,Palengke Central,Aling Nena,SM Supermarket,Puregold,Mang Juan\n';
  productsData.forEach(p => {
    csv += `"${p.name}","${p.category}","${p.unit}",${p.prices.join(',')}\n`;
  });
  const blob = new Blob([csv], { type: 'text/csv' });
  const a = document.createElement('a');
  a.href = URL.createObjectURL(blob); a.download = 'presyojuan_data.csv'; a.click();
  showToast('✅ CSV exported successfully');
}
function importXML(event) {
  const file = event.target.files[0];
  if (!file) return;

  const formData = new FormData();
  formData.append('xmlFile', file);

  showToast('⏳ Importing to database...');

  fetch('functions/import.php', {
    method: 'POST',
    body: formData
  })
    .then(r => r.json())
    .then(data => {
      if (data.success) {
        showToast('✅ ' + data.message);
        // Refresh the page data from the newly updated database
        fetch('functions/data.php')
          .then(r => r.text())
          .then(text => {
            const parser = new DOMParser();
            xmlData = parser.parseFromString(text, 'text/xml');
            parseData();
            // Re-init current page components
            if (document.getElementById('statsGrid')) initDashboard();
            if (document.getElementById('categoryFilter')) initCompare();
            if (document.getElementById('searchInput')) searchProducts();
          });
      } else {
        showToast('❌ ' + data.message);
      }
    })
    .catch(err => {
      console.error(err);
      showToast('❌ Error connecting to server');
    });

  // Also do local preview for immediate feedback
  const reader = new FileReader();
  reader.onload = function (e) {
    try {
      const parser = new DOMParser();
      const doc = parser.parseFromString(e.target.result, 'text/xml');
      if (doc.querySelector('parsererror')) { return; }
      document.getElementById('xmlPreview').innerHTML =
        `<pre style="padding:1rem;font-size:.8rem;overflow-x:auto;max-height:400px;color:var(--text-secondary)">${e.target.result.replace(/</g, '&lt;').replace(/>/g, '&gt;')}</pre>`;
    } catch (err) { }
  };
  reader.readAsText(file);
}

function previewXML() {
  fetch('functions/data.php').then(r => r.text()).then(text => {
    document.getElementById('xmlPreview').innerHTML =
      `<pre style="padding:1rem;font-size:.8rem;overflow-x:auto;max-height:400px;color:var(--text-secondary)">${text.replace(/</g, '&lt;').replace(/>/g, '&gt;')}</pre>`;
  });
}

// ── Modal Logic ──
function openCompareModal() {
  const modal = document.getElementById('compareModal');
  const table = document.getElementById('modalCompareTable');
  if (!modal || !table) return;

  const header = `<thead><tr><th>Product</th><th>Unit</th>${vendorNames.map(v => `<th>${v}</th>`).join('')}</tr></thead>`;
  const body = `<tbody>${productsData.map(p => {
    const min = Math.min(...p.prices);
    const cells = p.prices.map(pr => `<td class="${pr === min ? 'price-cheapest' : ''}">${fmt(pr)}</td>`).join('');
    return `<tr><td>${p.name}</td><td>${p.unit}</td>${cells}</tr>`;
  }).join('')}</tbody>`;

  table.innerHTML = header + body;
  modal.classList.add('show');
}
function closeCompareModal() {
  const modal = document.getElementById('compareModal');
  if (modal) modal.classList.remove('show');
}
