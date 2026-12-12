// Positions are in pot spacings. Resizing the garden never moves a plant or changes its progress.
export const potCount = 6;
export const fallTime = 0.46;
const growTime = 2.1;
const middle = (potCount - 1) / 2;

export class Garden {
  time = 0;
  cloud = middle;
  destination = middle;
  selected: number | null = null;
  watering = 0;
  plants = Array.from({ length: potCount }, () => ({ growth: 0, bloomedAt: Infinity }));
  blooms = 0;

  get won() {
    return this.blooms === potCount;
  }

  aim(position: number, drag = false) {
    if (this.won || !Number.isFinite(position)) return;
    const lane = Math.max(0, Math.min(potCount - 1, position));
    const next = Math.round(lane);
    if (this.selected !== next) this.watering = 0;
    this.selected = next;
    this.destination = drag ? lane : next;
  }

  step(direction: number) {
    this.aim(
      (this.selected ?? (direction < 0 ? Math.ceil(middle) : Math.floor(middle))) + direction,
    );
  }

  // Use exponential easing so a frame at 30 Hz covers the same distance as four at 120 Hz.
  // The first shower must reach the sprout before growth starts. Never catch up a long stall.
  advance(seconds: number) {
    const dt = Math.max(0, Math.min(seconds, 0.05));
    this.time += dt;
    this.cloud += (this.destination - this.cloud) * (1 - Math.exp(-15 * dt));
    if (this.selected === null || this.won) return;
    const plant = this.plants[this.selected];
    if (plant.growth === 1) return;
    this.watering += dt;
    const wet = Math.max(0, Math.min(dt, this.watering - fallTime));
    plant.growth = Math.min(1, plant.growth + wet / growTime);
    if (plant.growth >= 1 - 1e-9) {
      plant.growth = 1;
      plant.bloomedAt = this.time;
      this.blooms++;
      if (this.won) this.destination = middle;
    }
  }
}

export function layout(width: number, height: number) {
  const spacing = Math.min(width * 0.155, height * 0.25, 212);
  const pot = Math.min(spacing * 0.88, height * 0.16);
  const size = Math.min(width * 0.42, height * 0.335, 336);
  const x = (position: number) => width / 2 + (position - middle) * spacing;
  return {
    width,
    height,
    spacing,
    pot,
    size,
    x,
    base: height * (width < height ? 0.8 : 0.82),
    sky: height * 0.295,
    lane: (point: number) => (spacing ? middle + (point - width / 2) / spacing : middle),
  };
}
