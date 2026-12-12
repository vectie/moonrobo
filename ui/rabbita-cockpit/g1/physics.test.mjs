import { test } from "node:test";
import { strict as assert } from "node:assert";
import { readFileSync } from "node:fs";
import { createHash } from "node:crypto";
import { dynamics, visuals } from "./physics.js";
import { Simulation } from "./simulation.js";

const file = (path) => readFileSync(new URL("../public/" + path, import.meta.url), "utf8");
const xml = file("heldout/g1-model/scene.xml");
const manifest = JSON.parse(file("heldout/tracks/manifest.json"));
const pins = JSON.parse(file("g1/checkpoints.json"));
function shipped() {
  const engine = dynamics(xml);
  const files = new Map(engine.colliders.map((key) => [key, readFileSync(
    new URL("../public/heldout/g1-model/" + key + ".mesh", import.meta.url))]));
  engine.attach(files, true);
  return engine;
}

test("shipped G1 dynamics use the pinned model and all 29 joints", () => {
  assert.equal(createHash("sha256").update(xml).digest("hex"), pins.scene_sha256);
  const engine = shipped();
  assert.deepEqual([...engine.joints].sort(), [...manifest.robots.g1.joints].sort());
  assert.equal(engine.meshes.length, 35);
  assert.ok(engine.colliders.length > 0);
  const s = engine.createState();
  s.qpos[2] = 2;
  s.qpos[3] = 1;
  engine.evaluate(s, 4);
  assert.ok(Math.abs(s.qvel[2] + 0.1962) < 1e-10);
  assert.ok(s.geom_xpos.every(Number.isFinite));
  assert.equal(s.geom_xpos[2], s.qpos[2]);
  assert.ok(Math.abs(s.geom_xmat[8] - 1) < 1e-10);
  const before = s.qpos.slice();
  s.ctrl[1] = NaN;
  assert.throws(() => engine.evaluate(s,4), /Invalid MoonPhys/);
  assert.deepEqual(s.qpos, before);
});

test("G1 order, reset, independent overlays and bounded push", () => {
  const engine = shipped();
  const contract = {
    joints: [...manifest.robots.g1.joints].reverse(),
    default_q: Array(29).fill(0), action_scales: Array(29).fill(1)
  };
  const policy = {meta: {contract}, action: () => Array(29).fill(0)};
  const predictor = {delta: () => Array(70).fill(0)};
  const sim = new Simulation(engine,policy,predictor);
  const pose = { p:[0,0,1.5],r:[1,0,0,0,1,0,0,0,1],v:[0,0,0],w:[0,0,0],
    q:Array(29).fill(0), qd:Array(29).fill(0) };
  const clip = Array(8).fill(pose);
  sim.reset(clip);
  sim.step();
  const free = sim.read();
  assert.ok(free.p[2]<1.5);
  assert.equal(sim.wmData.qpos[2],1.5);
  assert.equal(sim.refData.qpos[2],1.5);
  sim.reset(clip);
  sim.step();
  assert.deepEqual(sim.read(),free);
  sim.reset(clip);
  sim.push();
  for(let i=0;i<5;i++) sim.step();
  assert.equal(sim.impulse,null);
  assert.ok(sim.read().v[0]>0);
  sim.dispose();
});

test("ground support resists falling and friction changes motion", () => {
  const model = shipped();
  const run = (mu) => {
    const s = model.createState();
    s.qpos[2] = 0.79;
    s.qpos[3] = 1;
    s.qvel[0] = 0.2;
    for (let i = 0; i < 20; i++) model.evaluate(s, 4, mu);
    assert.ok(s.qpos.every(Number.isFinite));
    return s;
  };
  const free = run(0), grip = run(1);
  // The same 80 substeps are pinned by the native MoonBit integration test.
  assert.ok(Math.abs(grip.qpos[2] - 0.7868799249642877) < 1e-7);
  assert.ok(Math.abs(grip.qpos[0] - 0.08266321333121084) < 1e-7);
  assert.ok(grip.qpos[2] > 0.65, "robot must remain supported");
  // A constrained foot can tip the pelvis forward. Measure slip at the sole.
  const foot = model.meshes.indexOf("meshes/left_ankle_roll_link.STL");
  assert.ok(foot >= 0);
  assert.ok(Math.abs(grip.geom_xpos[foot * 3]) < 0.001);
  assert.ok(Math.abs(free.geom_xpos[foot * 3]) > 0.01);
  assert.ok(Math.abs(grip.geom_xpos[foot * 3 + 2] - 0.035) < 0.001);
});

test("visual data is separate from dynamics and malformed inputs fail", () => {
  const model = dynamics(xml);
  assert.throws(() => dynamics(xml.replace("0.005\" integrator", "0.02\" integrator")));
  assert.throws(() => dynamics("<mujoco/>"));
  assert.throws(() => visuals(model, new Map()), /Missing G1/);
  const stl = new Uint8Array(134);
  const bytes = new DataView(stl.buffer);
  bytes.setUint32(80, 1, true);
  bytes.setFloat32(108,1,true);
  bytes.setFloat32(124,1,true);
  const meshes = new Map(model.meshes.map(name => [name,stl]));
  assert.throws(() => model.attach(new Map()), /Missing G1 collider/);
  const visual = visuals(model, meshes);
  assert.equal(visual.ngeom,model.meshes.length);
  assert.deepEqual([...visual.mesh_face.slice(0,3)], [0,1,2]);
  bytes.setFloat32(108,NaN,true);
  assert.throws(() => visuals(model,meshes), /Invalid G1 vertex/);
});
