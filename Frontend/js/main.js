/* =====================================================================
   Smart Waste Optimizer - JavaScript Utilities
   ===================================================================== */

/**
 * Toggle sidebar visibility on mobile
 */
function toggleSidebar() {
  const sidebar = document.getElementById('sidebar');
  sidebar.classList.toggle('show');
}

/**
 * Set the active nav link based on the current page
 */
function setActiveNav() {
  const currentPage = window.location.pathname.split('/').pop() || 'dashboard.html';
  document.querySelectorAll('.sidebar-nav .nav-link').forEach(link => {
    link.classList.remove('active');
    const href = link.getAttribute('href');
    if (href === currentPage) {
      link.classList.add('active');
    }
  });
}

/**
 * Format large numbers with commas
 */
function formatNumber(num) {
  return num.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ',');
}

/**
 * Animate a counter from 0 to target
 */
function animateCounter(element, target, duration = 1200) {
  let start = 0;
  const step = target / (duration / 16);
  const isDecimal = target % 1 !== 0;

  function update() {
    start += step;
    if (start >= target) {
      element.textContent = isDecimal ? target.toFixed(1) : formatNumber(target);
      return;
    }
    element.textContent = isDecimal ? start.toFixed(1) : formatNumber(Math.floor(start));
    requestAnimationFrame(update);
  }
  update();
}

/**
 * Initialize all counters on the page (elements with data-count attribute)
 */
function initCounters() {
  document.querySelectorAll('[data-count]').forEach(el => {
    const target = parseFloat(el.getAttribute('data-count'));
    animateCounter(el, target);
  });
}

/**
 * Search / filter table rows
 */
function filterTable(inputId, tableId) {
  const input = document.getElementById(inputId);
  if (!input) return;

  input.addEventListener('keyup', function () {
    const filter = this.value.toLowerCase();
    const rows = document.querySelectorAll(`#${tableId} tbody tr`);
    rows.forEach(row => {
      const text = row.textContent.toLowerCase();
      row.style.display = text.includes(filter) ? '' : 'none';
    });
  });
}

/**
 * Show a toast notification (uses Bootstrap toast if available)
 */
function showToast(message, type = 'success') {
  const toast = document.createElement('div');
  toast.className = `alert alert-${type} position-fixed bottom-0 end-0 m-3 fade-in`;
  toast.style.zIndex = '9999';
  toast.textContent = message;
  document.body.appendChild(toast);
  setTimeout(() => toast.remove(), 3000);
}

/**
 * Login form handler
 */
async function handleLogin(event) {
  event.preventDefault();

  const user = document.getElementById("username").value.trim();
  const pass = document.getElementById("password").value.trim();

  try {

    const response = await fetch(
      `http://127.0.0.1:3657/api/login?username=${encodeURIComponent(user)}&password=${encodeURIComponent(pass)}`,
      {
        method: "POST"
      }
    );

    const result = await response.json();

    if (result.status[0] === "success") {

      showToast("Login Successful!", "success");

      setTimeout(() => {
        window.location.href = "dashboard.html";
      }, 1000);

    } else {

      showToast("Invalid Username or Password", "danger");

    }

  } catch (err) {

    console.error(err);
    showToast("Cannot connect to backend.", "danger");

  }
}

async function handlePrediction(event) {
  event.preventDefault();

  const data = {
    area_name: document.getElementById("pred-area").value,
    rainfall: parseFloat(document.getElementById("pred-rainfall").value),
    temperature: parseFloat(document.getElementById("pred-temp").value),
    holiday: document.getElementById("pred-holiday").value,
    festival: document.getElementById("pred-festival").value,
    traffic: document.getElementById("pred-traffic").value
  };

  try {

    const response = await fetch("http://127.0.0.1:3657/api/predict", {
      method: "POST",
      headers: {
        "Content-Type": "application/json"
      },
      body: JSON.stringify(data)
    });

    const result = await response.json();

    if (result.status[0] !== "success") {
      showToast(result.message[0], "danger");
      return;
    }

    const prediction = result.data;

    document.getElementById("result-waste").textContent =
      prediction.predicted_waste_generated + " kg";

    const fillLevel = Math.min(
      100,
      Math.round((prediction.predicted_waste_generated / 8000) * 100)
    );

    document.getElementById("result-fill").textContent =
      fillLevel + "%";

    document.getElementById("result-collection").textContent =
      prediction.collection_required;

    const card = document.getElementById("result-collection-card");

    if (prediction.collection_required === "Yes") {
      card.className = "result-card danger-glow";
    } else {
      card.className = "result-card success-glow";
    }

    document.getElementById("prediction-results").classList.remove("d-none");

    showToast("Prediction Generated Successfully", "success");

  } catch (err) {

    console.error(err);
    showToast("Cannot connect to backend.", "danger");

  }
}

/**
 * Load Dashboard Data from Backend
 */
async function loadDashboard() {

  try {

    const response = await fetch("http://127.0.0.1:3657/api/dashboard");

    const result = await response.json();

    if (result.status[0] !== "success") {
      showToast("Failed to load dashboard", "danger");
      return;
    }

    const data = result.data;

    document.getElementById("totalAreas").textContent =
      formatNumber(data.Total_Areas[0]);

    document.getElementById("totalPopulation").textContent =
      formatNumber(data.Total_Population[0]);

    document.getElementById("collectionToday").textContent =
      formatNumber(data.Collection_Required_Today[0]);

    document.getElementById("overflowBins").textContent =
      formatNumber(data.Overflowing_Bins[0]);

  } catch (err) {

    console.error(err);
    showToast("Cannot load dashboard.", "danger");

  }

}


// Run on DOM ready
document.addEventListener('DOMContentLoaded', () => {
  setActiveNav();

  // Dashboard
  if (document.getElementById("totalAreas")) {
    loadDashboard();
  }

  // Statistics

});

