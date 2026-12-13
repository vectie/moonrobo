///|
/// Only inspect local, digest-verified, little-endian Float64 snapshots.
priv struct Blob {
  path : String
  sha256 : String
  count : Int64
  shape : Json
}

///|
priv struct Metrics {
  mut unequal : Int64
  mut violations : Int64
  mut maximum : Double
  mut dot : Double
  mut norm_a : Double
  mut norm_b : Double
  mut error : Double
}

///|
fn Metrics::new() -> Metrics {
  {
    unequal: 0L,
    violations: 0L,
    maximum: 0.0,
    dot: 0.0,
    norm_a: 0.0,
    norm_b: 0.0,
    error: 0.0,
  }
}

///|
fn Metrics::observe(self : Metrics, a : Double, b : Double) -> Unit raise {
  guard a.is_finite() && b.is_finite() else { fail("nonfinite snapshot value") }
  let d = a - b
  if a != b {
    self.unequal += 1L
  }
  if d.abs() > 2.0e-6 + 2.0e-4 * b.abs() {
    self.violations += 1L
  }
  self.maximum = self.maximum.max(d.abs())
  self.dot += a * b
  self.norm_a += a * a
  self.norm_b += b * b
  self.error += d * d
}

///|
async fn index(root : String) -> Map[String, Blob] {
  guard @json.parse(@fs.read_file(root + "/boundaries.json").text())
    is { "records": Array(rows), .. } &&
    rows.length() < 512 else {
    fail("invalid boundary inventory")
  }
  let out = Map([])
  for row in rows {
    guard row
      is {
        "name": String(name),
        "blob": {
          "file": String(file),
          "count": n,
          "sha256": String(hash),
          "shape": shape,
          ..
        },
        ..
      } else {
      fail("invalid boundary row")
    }
    guard !out.contains(name) &&
      !file.is_empty() &&
      !file.contains("/") &&
      !file.contains("\\") &&
      file != ".." &&
      file != "." else {
      fail("duplicate boundary or nonlocal filename")
    }
    let count = match n {
      Number(v, ..) if v.trunc() == v => v.to_int64()
      String(s) => @string.parse_int64(s)
      _ => fail("invalid element count")
    }
    guard count > 0L && count <= 9007199254740991L else {
      fail("invalid element count")
    }
    let path = root + "/" + file
    guard @fs.kind(path, follow_symlink=false) == Regular else {
      fail("expected a regular local snapshot")
    }
    out[name] = { path, sha256: hash, count, shape, }
  }
  out
}

///|
/// Hash exactly the data consumed. A chunk never crosses a Double boundary.
async fn compare(a : Blob, b : Blob) -> Metrics {
  guard a.shape == b.shape && a.count == b.count else {
    fail("boundary shape mismatch")
  }
  let left = @fs.open(a.path, mode=ReadOnly)
  defer left.close()
  let right = @fs.open(b.path, mode=ReadOnly)
  defer right.close()
  let len = a.count * 8L
  guard left.size() == len && right.size() == len else {
    fail("boundary size mismatch")
  }
  let ha = @crypto.SHA256::new()
  let hb = @crypto.SHA256::new()
  let metrics = Metrics::new()
  for offset = 0L; offset < len; {
    let chunk = (len - offset).min(65536L)
    let x = left.read_exactly_at(chunk.to_int(), position=offset)
    let y = right.read_exactly_at(chunk.to_int(), position=offset)
    ha.update(x)
    hb.update(y)
    for i in 0..<(chunk.to_int() / 8) {
      metrics.observe(
        x.unsafe_read_uint64_le(i * 8).reinterpret_as_double(),
        y.unsafe_read_uint64_le(i * 8).reinterpret_as_double(),
      )
    }
    continue offset + chunk
  }
  guard left.size() == len &&
    right.size() == len &&
    @crypto.bytes_to_hex_string(ha.finalize()) == a.sha256 &&
    @crypto.bytes_to_hex_string(hb.finalize()) == b.sha256 else {
    fail("boundary digest mismatch")
  }
  metrics
}

///|
async fn report(native : String, smc : String) -> Json {
  let a = index(native)
  let b = index(smc)
  guard a.length() == b.length() else { fail("boundary name mismatch") }
  let sums = Metrics::new()
  let rows : Array[Json] = []
  let mut passed = true
  for name, left in a {
    guard b.get(name) is Some(right) else { fail("missing boundary: " + name) }
    let m = compare(left, right)
    rows.push({
      "name": Json(name),
      "count": Json(left.count.to_double()),
      "unequal": Json(m.unequal.to_double()),
      "violations": Json(m.violations.to_double()),
      "max_abs": Json(m.maximum),
    })
    if m.violations != 0L {
      passed = false
    }
    if name.has_prefix("raw-policy-") {
      sums.dot += m.dot
      sums.norm_a += m.norm_a
      sums.norm_b += m.norm_b
      sums.error += m.error
    }
  }
  let mut guards = true
  for root in [native, smc] {
    let path = root + "/training-guard.json"
    if !@fs.exists(path) ||
      !(@json.parse(@fs.read_file(path).text()) is { "passed": True, .. }) {
      guards = false
    }
  }
  let scale = (sums.norm_a * sums.norm_b).sqrt()
  guard scale > 0.0 && scale.is_finite() && sums.error.is_finite() else {
    fail("missing or degenerate raw policy gradient")
  }
  let reserve_failed = @fs.read_file(native + "/training.stdout.log")
    .text()
    .contains("exceeded32GiB allocator envelope or16GiB free reserve")
  {
    "scope": "same-input 32-step forward boundaries and RAW policy gradients; no performance claim",
    "native": Json(native),
    "smc": Json(smc),
    "atol": 2.0e-6,
    "rtol": 2.0e-4,
    "snapshots_hash_verified": true,
    "numerical_pass": Json(passed),
    "host_cgroup_guards_passed": Json(guards),
    "native_update_completed": Json(@fs.exists(native + "/result.json")),
    "native_stdout_reports_cuda_reserve_failure": Json(reserve_failed),
    "raw_policy_gradient_cosine": Json(sums.dot / scale),
    "raw_policy_gradient_relative_l2": Json((sums.error / sums.norm_b).sqrt()),
    "rows": Json(rows),
  }
}

///|
async fn main {
  guard @env.args()[1:] is [native, smc, output] else {
    fail("NATIVE SMC OUTPUT required")
  }
  @fs.write_file(
    output,
    report(native, smc).stringify(indent=2),
    create_mode=CreateNew,
  )
}
