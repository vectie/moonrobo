const degrees = 180 / Math.PI
const clamp = (value, limit) => Math.max(-limit, Math.min(limit, value))
export const angleLimit = 30
export const ticksPerDegree = 4096 / 360

function normalize({ x, y, z, w }) {
  const length = Math.hypot(x, y, z, w)
  return Number.isFinite(length) && length > 0
    ? [x / length, y / length, z / length, w / length]
    : null
}

export function headTarget(neutral, current) {
  const [a, b, c, d] = neutral
  const [x, y, z, w] = current
  // Rotate the forward vector by inverse(neutral) × current.
  const rx = d * x - a * w - b * z + c * y
  const ry = d * y + a * z - b * w - c * x
  const rz = d * z - a * y + b * x - c * w
  const rw = d * w + a * x + b * y + c * z
  const right = -2 * (rx * rz + rw * ry)
  const up = 2 * (rw * rx - ry * rz)
  const forward = 1 - 2 * (rx * rx + ry * ry)
  return [
    clamp(Math.atan2(right, forward) * degrees, angleLimit),
    clamp(-Math.asin(clamp(up, 1)) * degrees, angleLimit)
  ]
}

export class NeckPreview {
  position = [0, 0]
  target = [0, 0]
  active = false
  #released = false
  #neutral = null
  #lastSample = null
  #lastStep = 0
  #origin = [0, 0]

  reset() {
    this.#released = false
    this.#neutral = null
    this.#lastSample = null
    this.active = false
    this.target = [...this.position]
  }

  update(now, orientation, pressed) {
    const current = orientation && normalize(orientation)
    if (!current || !Number.isFinite(now) || typeof pressed !== 'boolean') {
      this.reset()
      return
    }
    const previous = this.#lastSample
    if (previous !== null && (now < previous || now - previous > 150)) this.reset()
    this.#lastSample = now
    if (!pressed) {
      this.#released = true
      this.active = false
      this.target = [...this.position]
      return
    }
    if (!this.active) {
      if (!this.#released) return
      this.#neutral = current
      this.#origin = [...this.position]
      this.#lastStep = now
      this.active = true
      this.#released = false
    }
    const limit = Math.round(angleLimit * ticksPerDegree)
    this.target = headTarget(this.#neutral, current).map((angle, axis) =>
      clamp(this.#origin[axis] + Math.round(angle * ticksPerDegree), limit))
    if (now - this.#lastStep < 50) return
    this.position = this.position.map((value, axis) => value + clamp(this.target[axis] - value, 1))
    this.#lastStep = now
  }
}

export function testOrientation(yaw, pitch) {
  const y = -yaw / (2 * degrees)
  const x = -pitch / (2 * degrees)
  return {
    x: Math.cos(y) * Math.sin(x), y: Math.sin(y) * Math.cos(x),
    z: -Math.sin(y) * Math.sin(x), w: Math.cos(y) * Math.cos(x)
  }
}
