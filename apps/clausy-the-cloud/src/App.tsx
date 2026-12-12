import { useEffect, useRef, useState, type PointerEvent } from "react";
import { GardenAudio } from "./audio";
import { Garden, layout, potCount } from "./game";
import { media, paint } from "./garden";

function Icon({
  type,
  off = false,
}: {
  type: "music" | "sound" | "replay" | "hand";
  off?: boolean;
}) {
  return (
    <svg
      aria-hidden="true"
      width="28"
      height="28"
      viewBox="0 0 32 32"
      stroke="currentColor"
      fill="none"
      strokeWidth="3.3"
      strokeLinecap="round"
      strokeLinejoin="round"
    >
      {type === "music" && (
        <>
          <path d="M11 24V8L26 5V21 M11 12L26 9" />
          <ellipse cx="7.5" cy="24.5" rx="4" ry="3" fill="currentColor" />
          <ellipse cx="22.5" cy="21.5" rx="4" ry="3" fill="currentColor" />
        </>
      )}
      {type === "sound" && (
        <>
          <path d="M4 12H9L16 6V26L9 20H4Z" fill="currentColor" />
          <path d="M21 12Q24 16 21 20M25 7Q33 16 25 25" />
        </>
      )}
      {type === "replay" && <path d="M6 6v8h8M6 14a10.8 10.8 0 1 1 2 10" />}
      {type === "hand" && (
        <g strokeWidth="2.2">
          <path
            d="M11 19V8a2.4 2.4 0 0 1 5 0v7c1-3 5-2 5 0 2-2 5-1 5 2 3-1 4 1 4 4 0 7-5 10-10 10-5 0-8-2-10-5l-5-6q-1-5 4-3z"
            fill="#fff"
          />
          <path d="M4 6 2 5M8 3 7 1M18 3 20 1M22 8 25 7M4 11 1 12" />
        </g>
      )}
      {off && <path d="M4 3L29 29" stroke="#e65768" strokeWidth="4" />}
    </svg>
  );
}

function preference(name: string) {
  try {
    return localStorage.getItem("clausy." + name) !== "off";
  } catch {
    return true;
  }
}

export default function App() {
  const canvas = useRef<HTMLCanvasElement>(null);
  const game = useRef(new Garden());
  const [audio] = useState(() => new GardenAudio());
  const [music, setMusic] = useState(() => preference("music"));
  const [sound, setSound] = useState(() => preference("sound"));
  const [blooms, setBlooms] = useState(0);
  const [selected, setSelected] = useState<number | null>(null);
  const [grown, setGrown] = useState<boolean[]>([]);
  const replay = useRef<HTMLButtonElement>(null);
  const won = blooms === potCount;

  function toggle(kind: "music" | "sound") {
    const on = kind === "music" ? !music : !sound;
    if (kind === "music") setMusic(on);
    else setSound(on);
    audio.unlock(kind === "music" ? on : music, kind === "sound" ? on : sound);
    if (kind === "sound" && on) void audio.play("water");
    try {
      localStorage.setItem("clausy." + kind, on ? "on" : "off");
    } catch {
      /* Private browsing */
    }
  }

  useEffect(() => {
    const surface = canvas.current!;
    const ctx = surface.getContext("2d")!;
    const reduced = matchMedia("(prefers-reduced-motion: reduce)");
    let board = layout(0, 0);
    let scale = 0;
    function resize() {
      const { width, height } = surface.getBoundingClientRect();
      board = layout(width, height);
      scale = window.devicePixelRatio;
      const ratio = Math.min(3, scale);
      surface.width = Math.round(width * ratio);
      surface.height = Math.round(height * ratio);
      ctx.setTransform(ratio, 0, 0, ratio, 0, 0);
      ctx.imageSmoothingQuality = "medium";
      paint(ctx, board, game.current, reduced.matches);
    }
    const observer = new ResizeObserver(resize);
    observer.observe(surface);
    resize();

    let last: number | undefined;
    let frame: number;
    function animate(now: number) {
      if (scale !== window.devicePixelRatio) resize();
      const garden = game.current;
      const before = garden.blooms;
      garden.advance((now - (last ?? now)) / 1000);
      last = now;
      if (garden.blooms !== before) {
        setBlooms(garden.blooms);
        setGrown(garden.plants.map((p) => p.growth === 1));
        void audio.play(garden.won ? "cheer" : "bloom");
      }
      paint(ctx, board, garden, reduced.matches);
      frame = requestAnimationFrame(animate);
    }
    function visibility() {
      last = undefined;
      audio.visibility(document.hidden);
      cancelAnimationFrame(frame);
      if (!document.hidden) frame = requestAnimationFrame(animate);
    }
    visibility();
    document.addEventListener("visibilitychange", visibility);
    return () => {
      observer.disconnect();
      document.removeEventListener("visibilitychange", visibility);
      cancelAnimationFrame(frame);
      audio.dispose();
    };
  }, [audio]);

  useEffect(() => {
    if (won) {
      replay.current?.focus({ preventScroll: true });
      return;
    }
    function key(event: KeyboardEvent) {
      if (event.metaKey || event.ctrlKey || event.altKey) return;
      if (event.key !== "ArrowLeft" && event.key !== "ArrowRight" && !/^[1-6]$/.test(event.key))
        return;
      event.preventDefault();
      if (event.repeat) return;
      audio.unlock(music, sound);
      const garden = game.current;
      const previous = garden.selected;
      if (event.key.startsWith("Arrow")) garden.step(event.key === "ArrowLeft" ? -1 : 1);
      else garden.aim(Number(event.key) - 1);
      setSelected(garden.selected);
      if (garden.selected !== previous) void audio.play("water");
    }
    window.addEventListener("keydown", key);
    return () => window.removeEventListener("keydown", key);
  }, [audio, music, sound, won]);

  function aim(lane: number, drag = false) {
    const garden = game.current;
    if (garden.won) return;
    const previous = garden.selected;
    garden.aim(lane, drag);
    if (garden.selected !== previous) {
      setSelected(garden.selected);
      if (!drag) void audio.play("water");
    }
  }
  function steer(event: PointerEvent<HTMLCanvasElement>, drag = false) {
    const rect = event.currentTarget.getBoundingClientRect();
    aim(layout(rect.width, rect.height).lane(event.clientX - rect.left), drag);
  }
  function reset() {
    game.current = new Garden();
    setSelected(null);
    setGrown([]);
    setBlooms(0);
    canvas.current?.focus({ preventScroll: true });
  }

  return (
    <main>
      <canvas
        ref={canvas}
        tabIndex={-1}
        aria-label="Water each pot by dragging Clausy or using the arrow keys or numbers 1 to 6."
        onPointerDown={(e) => {
          if (!e.isPrimary || e.button !== 0 || won) return;
          audio.unlock(music, sound);
          e.currentTarget.setPointerCapture(e.pointerId);
          steer(e);
        }}
        onPointerMove={(e) => {
          if (e.isPrimary && e.currentTarget.hasPointerCapture(e.pointerId)) steer(e, true);
        }}
        onPointerUp={(e) => {
          if (!e.isPrimary || !e.currentTarget.hasPointerCapture(e.pointerId)) return;
          audio.unlock(music, sound);
          steer(e);
        }}
        onLostPointerCapture={(e) => {
          if (e.isPrimary && game.current.selected !== null) aim(game.current.selected);
        }}
      />
      <header>
        <h1>
          <img alt="Clausy the Cloud" src={media + "title.webp"} />
        </h1>
        <div className="tally bubble" role="status" aria-label={blooms + " of 6 flowers in bloom"}>
          <img alt="" src={media + "flower0.webp"} />
          <span>
            {blooms} <span className="slash">/</span> 6
          </span>
        </div>
        <div className="audio">
          <button
            className="bubble"
            aria-label="Music"
            aria-pressed={music}
            onClick={() => toggle("music")}
          >
            <Icon type="music" off={!music} />
          </button>
          <button
            className="bubble"
            aria-label="Sound effects"
            aria-pressed={sound}
            onClick={() => toggle("sound")}
          >
            <Icon type="sound" off={!sound} />
          </button>
        </div>
      </header>
      {won ? (
        <section className="victory">
          <img src={media + "rainbow.webp"} alt="" />
          <h2>Garden in bloom!</h2>
          <button ref={replay} className="bubble" onClick={reset}>
            <Icon type="replay" />
            Play again
          </button>
        </section>
      ) : (
        <>
          <div className="pots">
            {Array.from({ length: potCount }, (_, i) => (
              <button
                key={i}
                aria-label={grown[i] ? "Pot " + (i + 1) + " in bloom" : "Water pot " + (i + 1)}
                aria-pressed={selected === i}
                onClick={() => {
                  audio.unlock(music, sound);
                  aim(i);
                }}
              />
            ))}
          </div>
          <div className="hint bubble">
            <Icon type="hand" />
            {selected === null
              ? "Tap a pot or drag Clausy"
              : grown[selected]
                ? "Pick another sprout!"
                : "Watch it grow!"}
          </div>
        </>
      )}
    </main>
  );
}
