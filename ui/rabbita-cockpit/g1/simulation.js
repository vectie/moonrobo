import {
  mv,
  tr,
  observation,
  goal,
  worldInput,
  integrate,
  flatten,
} from "./model.js";
export function quaternion(r) {
  const parts = [
    1 + r[0] + r[4] + r[8],
    1 + r[0] - r[4] - r[8],
    1 - r[0] + r[4] - r[8],
    1 - r[0] - r[4] + r[8],
  ];
  const i = parts.indexOf(Math.max(...parts)),
    d = 2 * Math.sqrt(Math.max(parts[i], 1e-12));
  const q = [
    [d / 4, (r[7] - r[5]) / d, (r[2] - r[6]) / d, (r[3] - r[1]) / d],
    [(r[7] - r[5]) / d, d / 4, (r[1] + r[3]) / d, (r[2] + r[6]) / d],
    [(r[2] - r[6]) / d, (r[1] + r[3]) / d, d / 4, (r[5] + r[7]) / d],
    [(r[3] - r[1]) / d, (r[2] + r[6]) / d, (r[5] + r[7]) / d, d / 4],
  ][i];
  const n = Math.hypot(...q);
  return q.map((x) => x / n);
}
function rotation(q) {
  const [w, x, y, z] = q;
  return [
    1 - 2 * (y * y + z * z),
    2 * (x * y - z * w),
    2 * (x * z + y * w),
    2 * (x * y + z * w),
    1 - 2 * (x * x + z * z),
    2 * (y * z - x * w),
    2 * (x * z - y * w),
    2 * (y * z + x * w),
    1 - 2 * (x * x + y * y),
  ];
}
function pushHistory(prev, obs) {
  if (!prev.length) return Array.from({ length: 10 }, () => obs);
  return [...prev.slice(1), obs];
}
export class Simulation {
  constructor(model, policy, world) {
    this.model = model;
    this.policy = policy;
    this.world = world;
    this.bindJoints();
    this.data = model.createState();
    this.refData = model.createState();
    this.wmData = model.createState();
    this.power = true;
    this.noise = 0;
    this.friction = 1;
    this.prediction = true;
    this.stopOnFall = true;
  }
  bindJoints() {
    const { joints, default_q, action_scales } = this.policy.meta.contract;
    this.joints = joints.map((name) => this.model.joints.indexOf(name));
    if (this.joints.length !== 29 || this.joints.includes(-1) ||
        new Set(this.joints).size !== 29 || default_q.length !== 29 || action_scales.length !== 29)
      throw Error("G1 actuator mapping mismatch");
  }
  dispose() {
    this.data = this.refData = this.wmData = this.model = null;
  }
  setFriction(mu) {
    if (!Number.isFinite(mu) || mu < 0) throw Error("Invalid ground friction");
    this.friction = mu;
  }
  pose(data, s, clamp = false) {
    data.qpos.set(s.p, 0);
    data.qpos.set(quaternion(s.r), 3);
    data.qvel.set(s.v, 0);
    data.qvel.set(mv(tr(s.r), s.w), 3);
    this.joints.forEach((j, i) => {
      const [lower, upper] = this.model.limits[j];
      data.qpos[j + 7] = clamp
        ? Math.min(upper, Math.max(lower, s.q[i]))
        : s.q[i];
      data.qvel[j + 6] = s.qd[i];
    });
    this.model.evaluate(data);
  }
  read() {
    const d = this.data,
      r = rotation(d.qpos.slice(3, 7));
    return {
      p: Array.from(d.qpos.slice(0, 3)),
      r,
      v: Array.from(d.qvel.slice(0, 3)),
      w: mv(r, d.qvel.slice(3, 6)),
      q: this.joints.map((j) => d.qpos[7 + j]),
      qd: this.joints.map((j) => d.qvel[6 + j]),
    };
  }
  reset(clip, frame = 0) {
    this.clip = clip;
    this.i = frame;
    this.end = "";
    this.impulse = null;
    this.history = [];
    this.prev = Array(29).fill(0);
    this.rng = 178;
    this.tick = 0;
    this.bindJoints();
    this.data.ctrl.fill(0);
    this.pose(this.data, clip[frame], true);
    this.setFriction(this.friction);
    this.pred = this.read();
    this.predPrev = this.prev.slice();
    this.predHistory = [];
    this.pose(this.wmData, this.pred);
    this.pose(this.refData, clip[frame]);
    this.drift = 0;
  }
  push(dx = 1, dy = 0) {
    this.impulse = { n: 5, x: dx * 100, y: dy * 100 };
  }
  step() {
    if (this.end) return;
    const at = this.i,
      ref = this.clip[at],
      state = this.read(),
      c = this.policy.meta.contract,
      g = goal(this.clip, at);
    this.history = pushHistory(
      this.history,
      observation(state, this.prev, ref, c.default_q),
    );
    let action = this.power
      ? this.policy.action(this.history, g)
      : Array(29).fill(0);
    const noise = action.map(() => {
      this.rng = (Math.imul(1664525, this.rng) + 1013904223) >>> 0;
      return (this.rng / 2147483648 - 1) * this.noise;
    });
    action = action.map((x, i) => x + noise[i]);
    if (this.prediction) {
      // Each horizon starts at the actual simulated state and policy history.
      // Subsequent actions use the predicted state and its own action history.
      if (this.tick % 32 === 0) {
        this.pred = state;
        this.predPrev = this.prev;
        this.predHistory = this.history.slice();
      } else
        this.predHistory = pushHistory(
          this.predHistory,
          observation(this.pred, this.predPrev, ref, c.default_q),
        );
      let a = this.power
        ? this.policy.action(this.predHistory, g)
        : Array(29).fill(0);
      a = a.map((x, i) => x + noise[i]);
      this.pred = integrate(
        this.pred,
        this.world.delta(worldInput(this.pred, a, this.friction)),
      );
      this.predPrev = a;
    }
    this.joints.forEach((j, i) => {
      this.data.ctrl[j] = c.default_q[i] + c.action_scales[i] * action[i];
    });
    this.model.evaluate(this.data, 4, this.friction, this.impulse);
    if (this.impulse && --this.impulse.n === 0) this.impulse = null;
    this.prev = action;
    this.i++;
    this.tick++;
    const next = this.clip[this.i],
      now = this.read();
    this.pose(this.refData, next);
    if (!flatten(now).every(Number.isFinite))
      throw Error("Nonfinite MoonPhys state");
    if (this.prediction) {
      if (!flatten(this.pred).every(Number.isFinite))
        throw Error("Nonfinite learned prediction");
      this.pose(this.wmData, this.pred);
      this.drift = Math.hypot(...this.pred.p.map((x, j) => x - now.p[j]));
    }
    if (
      this.stopOnFall &&
      (Math.abs(next.p[2] - now.p[2]) > 0.25 ||
        Math.abs(next.r[8] - now.r[8]) > 0.8)
    )
      this.end = "Reference-relative termination";
    else if (this.i >= this.clip.length - 1) this.end = "Motion complete";
  }
}
