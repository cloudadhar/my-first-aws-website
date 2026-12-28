// Firecrackers! Rockets fly up and burst behind the message.
// Click or tap anywhere to launch one yourself.
const canvas = document.getElementById("sky");
const ctx = canvas.getContext("2d");
// TRY IT: add your own colours here
const colours = ["#ff9900", "#ffc400", "#ffffff", "#ff5c5c", "#4db8ff", "#5ee08a"];
const pick = (list) => list[Math.floor(Math.random() * list.length)];
const between = (a, b) => a + Math.random() * (b - a);
let width, height, rockets = [], sparks = [], nextLaunch = 0, last = 0;

function resize() {
  const scale = Math.min(window.devicePixelRatio || 1, 2);
  width = window.innerWidth;
  height = window.innerHeight;
  canvas.width = width * scale;
  canvas.height = height * scale;
  ctx.setTransform(scale, 0, 0, scale, 0, 0);
}

function launch(x, y) {
  rockets.push({ x, y: height, target: y, colour: pick(colours) });
}

function burst(x, y, colour) {
  const size = Math.min(width, height) * between(0.9, 1.5);
  const second = pick(colours);
  for (let i = 0; i < 170; i++) {
    const angle = Math.random() * Math.PI * 2;
    const speed = size * Math.sqrt(Math.random());
    sparks.push({
      x, y, vx: Math.cos(angle) * speed, vy: Math.sin(angle) * speed,
      life: 1, fade: between(0.5, 0.9), colour: i % 3 ? colour : second,
    });
  }
}

function frame(now) {
  const dt = Math.min((now - last) / 1000, 0.05);
  last = now;
  ctx.clearRect(0, 0, width, height);

  if (now > nextLaunch) {
    launch(between(width * 0.1, width * 0.9), between(height * 0.12, height * 0.45));
    nextLaunch = now + between(350, 900);
  }

  ctx.lineCap = "round";
  ctx.lineWidth = 4;
  rockets = rockets.filter((r) => {
    r.y -= height * 1.1 * dt;
    ctx.strokeStyle = r.colour;
    ctx.beginPath();
    ctx.moveTo(r.x, r.y);
    ctx.lineTo(r.x, r.y + 22);
    ctx.stroke();
    if (r.y > r.target) return true;
    burst(r.x, r.y, r.colour);
    return false;
  });

  ctx.lineWidth = 3.5;
  sparks = sparks.filter((s) => {
    const drag = Math.exp(-1.8 * dt);
    s.vx *= drag;
    s.vy = s.vy * drag + 110 * dt;
    s.x += s.vx * dt;
    s.y += s.vy * dt;
    s.life -= s.fade * dt;
    if (s.life <= 0) return false;
    ctx.globalAlpha = Math.min(1, s.life * 1.8);
    ctx.strokeStyle = s.colour;
    ctx.beginPath();
    ctx.moveTo(s.x, s.y);
    ctx.lineTo(s.x - s.vx * 0.09, s.y - s.vy * 0.09);
    ctx.stroke();
    return true;
  });
  ctx.globalAlpha = 1;
  requestAnimationFrame(frame);
}

// Respect people who have turned animations off on their device
if (!window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
  resize();
  window.addEventListener("resize", resize);
  window.addEventListener("pointerdown", (event) => launch(event.clientX, event.clientY));
  requestAnimationFrame((now) => { last = now; frame(now); });
}
