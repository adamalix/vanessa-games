import { media } from "./garden";

type Clip = "meadow" | "bloom" | "cheer" | "water";

export class GardenAudio {
  private context?: AudioContext;
  private music?: AudioBufferSourceNode;
  private effects?: GainNode;
  private buffers = new Map<Clip, Promise<AudioBuffer>>();
  private playing = false;
  private enabled = true;

  // AudioContext must be unlocked by a gesture, including on the first touch in Safari.
  unlock(music: boolean, effects: boolean) {
    if (!window.AudioContext || (!music && !effects && !this.context)) return;
    if (!this.context) {
      this.context = new AudioContext({ latencyHint: "interactive" });
      this.effects = this.context.createGain();
      this.effects.connect(this.context.destination);
    }
    if (this.context.state !== "running") void this.context.resume();
    this.enabled = effects;
    this.effects!.gain.value = effects ? 1 : 0;
    if (this.playing === music) return;
    this.playing = music;
    if (music) void this.play("meadow");
    else {
      this.music?.stop();
      this.music = undefined;
    }
  }

  async play(name: Clip) {
    const ctx = this.context;
    if (!ctx || (!this.enabled && name !== "meadow")) return;
    try {
      let buffer = this.buffers.get(name);
      if (!buffer) {
        buffer = fetch(media + name + ".mp3")
          .then((r) => r.arrayBuffer())
          .then((data) => ctx.decodeAudioData(data));
        this.buffers.set(name, buffer);
      }
      const sample = await buffer;
      if (ctx !== this.context || document.hidden) return;
      const node = ctx.createBufferSource();
      node.buffer = sample;
      if (name === "meadow") {
        if (!this.playing || this.music) return;
        node.loop = true;
        node.connect(ctx.destination);
        this.music = node;
      } else {
        node.connect(this.effects!);
      }
      node.start();
    } catch {
      // A failed download shouldn't stop play. Allow the next gesture to retry it.
      this.buffers.delete(name);
      if (name === "meadow") this.playing = false;
    }
  }

  visibility(hidden: boolean) {
    if (hidden) void this.context?.suspend();
    else if (this.context) {
      void this.context.resume();
      if (this.playing && !this.music) void this.play("meadow");
    }
  }

  dispose() {
    void this.context?.close();
    this.context = undefined;
    this.music = undefined;
    this.playing = false;
    this.buffers.clear();
  }
}
