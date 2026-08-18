// ─────────────────────────────────────────────
//  Admin Cleanup Menu  |  html/app.js
// ─────────────────────────────────────────────

let currentRadius = 0;
let notifyTimeout = null;

// FiveM injects GetParentResourceName() into every NUI page.
// Using it means the fetch URL is always correct regardless of
// what you name the resource folder.
const RESOURCE_NAME = (typeof GetParentResourceName === "function")
    ? GetParentResourceName()
    : "fivem-admin-cleanup"; // fallback for browser testing only

function nuiFetch(endpoint, data) {
    return fetch(`https://${RESOURCE_NAME}/${endpoint}`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(data || {})
    }).catch(() => {}); // swallow network errors silently
}

// ── NUI Message Listener ─────────────────────
window.addEventListener("message", (e) => {
    const d = e.data;
    if (!d || !d.action) return;

    if (d.action === "toggle") {
        const menu = document.getElementById("menu");
        if (d.show) {
            menu.classList.add("open");
        } else {
            menu.classList.remove("open");
        }
    }

    if (d.action === "notify") {
        showNotify(d.type || "success", d.message || "Done");
    }
});

// ── Close ─────────────────────────────────────
function closeMenu() {
    nuiFetch("close");
    document.getElementById("menu").classList.remove("open");
}

// ── ESC key ───────────────────────────────────
document.addEventListener("keydown", (e) => {
    if (e.key === "Escape") closeMenu();
});

// ── Radius ────────────────────────────────────
function updateRadius(val) {
    currentRadius = parseInt(val);
    const display = document.getElementById("radiusDisplay");
    display.textContent = currentRadius === 0 ? "GLOBAL" : currentRadius + "m";

    document.querySelectorAll(".preset").forEach(btn => btn.classList.remove("active"));
    const presets = [0, 50, 100, 200, 500];
    document.querySelectorAll(".preset").forEach((btn, i) => {
        if (presets[i] === currentRadius) btn.classList.add("active");
    });
}

function setRadius(val) {
    currentRadius = val;
    document.getElementById("radiusSlider").value = val;
    updateRadius(val);
}

// ── Actions ───────────────────────────────────
function doClean(action) {
    nuiFetch(action, { radius: currentRadius });

    const btns = {
        cleanVehicles: ".btn-vehicles",
        cleanPeds:     ".btn-peds",
        cleanProps:    ".btn-props",
        cleanAll:      ".btn-all"
    };
    const btn = document.querySelector(btns[action]);
    if (btn) {
        btn.style.transition = "opacity .05s";
        btn.style.opacity = "0.5";
        setTimeout(() => {
            btn.style.opacity = "";
            btn.style.transition = "";
        }, 150);
    }

    showNotify("warn", "Sending cleanup request…");
}

// ── Notifications ─────────────────────────────
function showNotify(type, message) {
    const el = document.getElementById("notify");
    el.textContent = "● " + message.toUpperCase();
    el.className = "show " + (type || "success");
    clearTimeout(notifyTimeout);
    notifyTimeout = setTimeout(() => {
        el.classList.remove("show");
    }, 3200);
}
