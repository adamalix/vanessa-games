import assert from "node:assert/strict";
import { test } from "node:test";
import { Garden, layout } from "../src/game.ts";

function advance(game, seconds, hz = 60) {
  for (let i = 0; i < Math.round(seconds * hz); i++) game.advance(1 / hz);
}

test("flight and watering match the iOS timings at different refresh rates", () => {
  for (const hz of [30, 60, 90, 120, 144]) {
    const game = new Garden();
    game.aim(0);
    advance(game, 0.5, hz);
    assert.ok(Math.abs(game.cloud - 2.5 * Math.exp(-7.5)) < 1e-9);
    advance(game, 1, hz);
    assert.ok(Math.abs(game.plants[0].growth - 1.04 / 2.1) < 1e-9);
    advance(game, 1, hz);
    assert.equal(game.blooms, 0);
    advance(game, 0.1, hz);
    assert.equal(game.blooms, 1);
  }
});

test("only water a chosen sprout after the rain arrives, preserving progress across drags", () => {
  const game = new Garden();
  advance(game, 5);
  assert.ok(game.plants.every((plant) => plant.growth === 0));
  game.aim(0);
  game.advance(60);
  advance(game, 0.4);
  assert.equal(game.plants[0].growth, 0);
  advance(game, 1);
  const saved = game.plants[0].growth;
  assert.ok(saved > 0);
  game.aim(4.7, true);
  assert.equal(game.destination, 4.7);
  game.aim(4.7);
  assert.equal(game.destination, 5);
  advance(game, 3);
  assert.equal(game.plants[0].growth, saved);
  game.aim(0);
  advance(game, 1.6);
  assert.equal(game.blooms, 2);
  assert.ok(game.plants.slice(1, 5).every((plant) => plant.growth === 0));
});

test("arrow keys pick adjacent plants and clamp at both edges", () => {
  const game = new Garden();
  game.step(1);
  assert.equal(game.selected, 3);
  for (let i = 0; i < 10; i++) game.step(-1);
  assert.equal(game.selected, 0);
  for (let i = 0; i < 10; i++) game.step(1);
  assert.equal(game.selected, 5);
});

test("all six pot widths remain playable on narrow, short and wide screens", () => {
  for (const [width, height] of [
    [320, 568],
    [844, 390],
    [1024, 1366],
    [1920, 1080],
  ]) {
    const board = layout(width, height);
    const game = new Garden();
    for (let i = 0; i < 6; i++) {
      for (const side of [-0.5, 0.5]) {
        const x = board.x(i) + side * board.pot;
        assert.ok(x > 0 && x < width);
        game.aim(board.lane(x));
        assert.equal(game.selected, i);
      }
    }
  }
});

test("the last distinct bloom ends a round and locks movement until replay", () => {
  const game = new Garden();
  for (const i of [5, 0, 2, 3, 4, 5, 2, 1]) {
    assert.equal(game.won, false);
    game.aim(i);
    advance(game, 3);
  }
  assert.equal(game.blooms, 6);
  assert.equal(game.won, true);
  game.step(1);
  assert.equal(game.selected, 1);
  assert.equal(new Garden().blooms, 0);
});
