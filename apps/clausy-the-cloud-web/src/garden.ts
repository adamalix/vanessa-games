import { type Garden, fallTime, type layout, potCount } from "./game";

export const media = import.meta.env.BASE_URL + "garden/";
const images = [
  "clausy",
  "happy",
  "pot",
  "drop",
  "sprout",
  "spark",
  ...Array.from({ length: potCount }, (_, i) => "flower" + i),
];
const sprites = new Map(
  images.map((name) => {
    const image = new Image();
    image.src = media + name + ".webp";
    return [name, image];
  }),
);

type Board = ReturnType<typeof layout>;

// Keep the static scenery outside the canvas. Only the actors need a new frame.
export function paint(ctx: CanvasRenderingContext2D, board: Board, game: Garden, reduced: boolean) {
  const { width, height, x, sky, pot, size, base } = board;
  const idle = reduced ? 0 : game.time;
  const cloudX = Math.max(size * 0.51, Math.min(width - size * 0.51, x(game.cloud)));
  const cloudY = sky + Math.sin(idle * 2.3) * size * 0.023;

  ctx.clearRect(0, 0, width, height);
  function sprite(id: string, cx: number, cy: number, w: number, angle = 0) {
    const asset = sprites.get(id)!;
    if (!asset.naturalWidth || w <= 0) return;
    const h = (w * asset.naturalHeight) / asset.naturalWidth;
    ctx.save();
    ctx.translate(cx, cy);
    ctx.rotate(angle);
    ctx.drawImage(asset, -w / 2, -h / 2, w, h);
    ctx.restore();
  }
  function oval(cx: number, cy: number, rx: number, ry: number, color: string) {
    ctx.beginPath();
    ctx.ellipse(cx, cy, rx, ry, 0, 0, Math.PI * 2);
    ctx.fillStyle = color;
    ctx.fill();
  }

  game.plants.forEach(({ growth, bloomedAt }, index) => {
    const px = x(index);
    const selected = game.selected === index && growth < 1;
    const soil = base - pot * 0.63;
    const swing = Math.sin(idle * 2.6 + index * 2) * pot * 0.025;
    const stem = pot * 0.24 + growth * height * (index % 2 === 0 ? 0.119 : 0.145);
    const tip = soil - stem;
    const since = game.time - bloomedAt;

    oval(px, base, pot * 0.63, pot * 0.109, "#39671944");
    if (selected) {
      const radius = pot * 1.05;
      const light = ctx.createRadialGradient(px, soil, 0, px, soil, radius);
      light.addColorStop(0, "#fffaa3");
      light.addColorStop(1, "#fff8a000");
      ctx.fillStyle = light;
      ctx.fillRect(px - radius, soil - radius, 2 * radius, 2 * radius);
      oval(px, base, pot * 0.59, pot * 0.091, "#fff78d");
    }
    sprite("pot", px, base - pot * 0.4, pot);
    ctx.beginPath();
    ctx.moveTo(px, soil);
    ctx.lineTo(px + swing, tip);
    ctx.lineCap = "round";
    ctx.lineWidth = pot * 0.084;
    ctx.strokeStyle = "#196b3c";
    ctx.stroke();
    ctx.strokeStyle = "#77ce36";
    ctx.lineWidth = pot * 0.036;
    ctx.stroke();
    const leaf = pot * (0.8 + 0.058 * Math.sin(index * 4));
    sprite("sprout", px + swing * 0.5, soil - stem * 0.36 - leaf * 0.18, leaf, (swing / pot) * 3);
    if (growth > 0.35) {
      sprite(
        "sprout",
        px + swing * 0.75,
        soil - stem * 0.62,
        pot * Math.min(0.57, (growth - 0.35) * 2),
        -0.16,
      );
    }
    const pop = reduced || since < 0 ? 0 : 0.22 * Math.exp(-6 * since) * Math.sin(19 * since);
    sprite("flower" + index, px + swing, tip, pot * (growth * 0.92 + pop), (swing / pot) * 2);
    if (since >= 0 && since < 0.85 && !reduced) {
      for (let i = 0; i < 9; i++) {
        const angle = (i * Math.PI * 2) / 9;
        const distance = pot * (0.42 + since * 0.68);
        const sx = px + Math.cos(angle) * distance;
        const sy = tip + Math.sin(angle) * distance - since * pot * 0.4;
        sprite("spark", sx, sy, pot * 0.23 * (1 - since / 0.85), since);
      }
    }
    if (selected && game.watering > fallTime) {
      for (let i = 0; i < 4; i++) {
        const t = (game.time * 3.1 + i * 0.25) % 1;
        oval(
          px + pot * (i % 2 === 0 ? 1 : -1) * t * 0.34,
          tip - pot * 0.4 * t * (1 - t),
          pot * 0.044 * (1 - t),
          pot * 0.044 * (1 - t),
          "#c3fcff",
        );
      }
    }
  });

  const target = game.selected;
  const plant = target === null ? null : game.plants[target];
  const justBloomed = plant?.growth === 1 && game.time - plant.bloomedAt < 0.8;
  if (game.won) return;
  // Drops follow a continuous curve toward the pot, even at the narrow edges of a phone.
  const start = cloudY + size * 0.235;
  const preview = target === null;
  const end = preview
    ? start + height * 0.224
    : base - pot * 0.87 - plant!.growth * height * (target % 2 === 0 ? 0.119 : 0.145);
  if (preview || plant!.growth < 1) {
    const duration = preview ? 1.15 : fallTime;
    const count = preview ? 12 : 16;
    const time = preview ? idle + duration : game.watering;
    for (let i = 0; i < count; i++) {
      const t = (time / duration + i / count) % 1;
      if (t * duration > time) continue;
      const spread = Math.sin(i * 23.4) * size * 0.245;
      const to = preview ? cloudX + spread * 0.9 : x(target) + spread * 0.24;
      const from = cloudX + spread;
      ctx.globalAlpha = Math.min(1, (1 - t) * (preview ? 1.65 : 7));
      sprite(
        "drop",
        from + (to - from) * t,
        start + (end - start) * (t * 0.64 + t * t * 0.36),
        size * (0.033 + 0.014 * (i % 3)),
        ((from - to) / (end - start)) * 0.66,
      );
    }
    ctx.globalAlpha = 1;
  }
  const tilt = Math.max(-0.13, Math.min(0.13, (game.destination - game.cloud) * 0.14));
  sprite(
    justBloomed || idle % 4.2 > 4.05 ? "happy" : "clausy",
    cloudX,
    cloudY,
    size,
    reduced ? 0 : tilt,
  );
  for (const side of [-1, 1]) {
    const pulse = Math.sin(idle * 3 + side) * 0.014;
    sprite(
      "spark",
      cloudX + side * size * 0.514,
      cloudY - size * (side < 0 ? 0.142 : 0.193),
      size * (0.092 + pulse),
    );
    sprite(
      "spark",
      cloudX + side * size * 0.59,
      cloudY - size * (side < 0 ? 0.062 : 0.107),
      size * (0.046 - pulse),
    );
  }
}
