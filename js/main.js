/* ═══════════ MARGA 809 — interactions ═══════════ */

/* ---------- Ember particles ---------- */
const canvas = document.getElementById("embers");
const ctx = canvas.getContext("2d");
let W, H, embers = [];

function resize() {
  W = canvas.width = window.innerWidth;
  H = canvas.height = window.innerHeight;
}
window.addEventListener("resize", resize);
resize();

const EMBER_COUNT = Math.min(70, Math.floor(W / 18));
function spawnEmber(fromBottom = false) {
  return {
    x: Math.random() * W,
    y: fromBottom ? H + 10 : Math.random() * H,
    r: Math.random() * 2.2 + 0.6,
    vy: -(Math.random() * 0.7 + 0.25),
    vx: (Math.random() - 0.5) * 0.4,
    life: Math.random() * 0.5 + 0.5,
    hue: Math.random() < 0.7 ? 8 : 25, // red / orange
    flicker: Math.random() * Math.PI * 2,
  };
}
for (let i = 0; i < EMBER_COUNT; i++) embers.push(spawnEmber());

function tick() {
  ctx.clearRect(0, 0, W, H);
  for (let e of embers) {
    e.y += e.vy;
    e.x += e.vx + Math.sin(e.y * 0.01 + e.flicker) * 0.3;
    e.life -= 0.0012;
    if (e.y < -10 || e.life <= 0) Object.assign(e, spawnEmber(true));
    const alpha = Math.max(0, e.life) * (0.55 + 0.45 * Math.sin(Date.now() * 0.005 + e.flicker));
    ctx.beginPath();
    ctx.arc(e.x, e.y, e.r, 0, Math.PI * 2);
    ctx.fillStyle = `hsla(${e.hue}, 100%, 55%, ${alpha})`;
    ctx.shadowColor = `hsla(${e.hue}, 100%, 50%, ${alpha})`;
    ctx.shadowBlur = 8;
    ctx.fill();
  }
  ctx.shadowBlur = 0;
  requestAnimationFrame(tick);
}
tick();

/* ---------- Reveal on scroll ---------- */
const observer = new IntersectionObserver(
  (entries) => entries.forEach((en) => en.isIntersecting && en.target.classList.add("visible")),
  { threshold: 0.12 }
);
document.querySelectorAll(".reveal").forEach((el) => observer.observe(el));

/* ---------- Animated counters ---------- */
const counterObserver = new IntersectionObserver((entries) => {
  entries.forEach((en) => {
    if (!en.isIntersecting) return;
    const el = en.target;
    counterObserver.unobserve(el);
    const target = parseInt(el.dataset.count, 10);
    const dur = 1600;
    const start = performance.now();
    function step(now) {
      const p = Math.min(1, (now - start) / dur);
      const eased = 1 - Math.pow(1 - p, 3);
      el.textContent = Math.floor(target * eased);
      if (p < 1) requestAnimationFrame(step);
      else el.textContent = target;
    }
    requestAnimationFrame(step);
  });
}, { threshold: 0.5 });
document.querySelectorAll(".stat-num").forEach((el) => counterObserver.observe(el));

/* ---------- Mobile nav ---------- */
const navToggle = document.getElementById("navToggle");
const navLinks = document.getElementById("navLinks");
navToggle.addEventListener("click", () => navLinks.classList.toggle("open"));
navLinks.querySelectorAll("a").forEach((a) =>
  a.addEventListener("click", () => navLinks.classList.remove("open"))
);

/* ---------- Join form ---------- */
const joinForm = document.getElementById("joinForm");
const formStatus = document.getElementById("formStatus");
joinForm.addEventListener("submit", (e) => {
  e.preventDefault();
  const nama = new FormData(joinForm).get("nama") || "Jiwa Tanpa Nama";
  formStatus.textContent = `⛧ Sumpahmu telah tercatat, ${nama}. Kegelapan akan memanggilmu. ⛧`;
  joinForm.reset();
  setTimeout(() => (formStatus.textContent = ""), 7000);
});
