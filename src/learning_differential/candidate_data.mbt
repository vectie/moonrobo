///|
fn simple_kinematics() -> @aligned.Kinematics {
  {
    bodies: [
      {
        name: "SimpleKinematics",
        parent: -1,
        joint: -1,
        axis: [0.0, 0.0, 1.0],
        offset_p: [0.0, 0.0, 0.0],
        offset_rotation: @aligned.identity(),
        pivot: [0.0, 0.0, 0.0],
        qref: 0.0,
      },
    ],
    tracked: [0],
    q_lo: Array::make(29, -3.0),
    q_hi: Array::make(29, 3.0),
  }
}

///|
fn field(value : Json, name : String) -> Json raise {
  guard value is Object(fields) && fields.get(name) is Some(result) else {
    fail("missing differential schema field: " + name)
  }
  result
}

///|
fn candidate_motion(
  input : Map[String, @artifacts.NumericArray],
) -> @aligned.MotionLibrary raise {
  let raw = rows(input, "motion.raw", 36)
  @aligned.MotionLibrary::new(
    [
      {
        name: "source-bound-clip",
        sha256: "source-bound-in-manifest",
        rows: raw,
      },
    ],
    simple_kinematics(),
    source_fps=number(input, "config.source_fps", default=30.0),
    compute_body_features=false,
  )
}

///|
pub fn candidate_motion_fields(
  input : Map[String, @artifacts.NumericArray],
) -> Map[String, @artifacts.NumericArray] raise {
  let motion = candidate_motion(input)
  let states = motion.states
  let n = states.length()
  let output : Map[String, @artifacts.NumericArray] = Map([])
  for
    (name, data) in [
      (
        "clip_len",
        motion.clip_end.mapi((i, end) => {
          (end - motion.clip_start[i] + 1).to_double()
        }),
      ),
      ("clip_start", motion.clip_start.map(x => x.to_double())),
      ("clip_end", motion.clip_end.map(x => x.to_double())),
      ("clip_id", motion.clip_id.map(x => x.to_double())),
    ] {
    output[name] = array([data.length()], data, dtype="<i8")
  }
  for
    (name, width, data) in [
      ("root_p", 3, states.map(s => s.p)),
      ("root_R", 9, states.map(s => s.rotation)),
      ("root_v", 3, states.map(s => s.v)),
      ("root_w", 3, states.map(s => s.w)),
      ("q", 29, states.map(s => s.q)),
      ("qd", 29, states.map(s => s.qd)),
      (
        "root_v_local",
        3,
        states.map(s => @aligned.mat_vec(@aligned.transpose(s.rotation), s.v)),
      ),
      (
        "root_w_local",
        3,
        states.map(s => @aligned.mat_vec(@aligned.transpose(s.rotation), s.w)),
      ),
    ] {
    output[name] = array(
      if name == "root_R" {
        [n, 3, 3]
      } else {
        [n, width]
      },
      flatten(data),
    )
  }
  output["root_gz"] = array([n], states.map(s => s.rotation[8]))
  output["future_frames"] = array(
    [n, 10],
    flatten(
      Array::makei(n, f => motion.future_frames(f, 10).map(x => x.to_double())),
    ),
    dtype="<i8",
  )
  output["goals"] = array(
    [n, 730],
    flatten(Array::makei(n, f => motion.goal(f, 10))),
  )
  output
}

///|
/// Full original catalog validation streams every CSV and verifies actual bytes.
pub async fn verify_catalog40(
  folder : String,
  manifest_sha256 : String,
) -> Map[String, @artifacts.NumericArray] {
  let data = @fs.read_file(folder + "/motion-manifest.json").binary()
  guard @artifacts.sha256(data) == manifest_sha256 else {
    fail("acquired catalog SHA changed")
  }
  let json = @json.parse(@utf8.decode(data))
  let source : String = @json.from_json(field(json, "source_revision"))
  guard source == "ce1572906efe6157840e8474d5a0d7aa87481e74" else {
    fail("acquired source revision differs")
  }
  let clips : Array[Json] = @json.from_json(field(json, "clips"))
  guard clips.length() == 40 else { fail("expected all 40 acquired sources") }
  let split = field(json, "splits")
  guard field(split, "train") == field(split, "evaluation") else {
    fail("catalog split identities differ")
  }
  let fps : Double = @json.from_json(field(json, "source_fps"))
  let mut frames = 0
  let mut resampled = 0
  for clip in clips {
    let filename : String = @json.from_json(field(clip, "path"))
    let sha : String = @json.from_json(field(clip, "sha256"))
    let expected : Int32 = @json.from_json(field(clip, "source_frames"))
    let bytes = verify_file(folder, { path: filename, sha256: sha, })
    let raw = @aligned.parse_motion_csv(@utf8.decode(bytes))
    guard raw.length() == expected &&
      raw.all(row => {
        row[3:7].fold(init=0.0, (sum, x) => sum + x * x).sqrt() > 0.99
      }) else {
      fail("acquired source shape/quaternion differs: " + filename)
    }
    frames += raw.length()
    resampled += @math.floor((raw.length() - 1).to_double() / fps / 0.02).to_int() +
      1
  }
  guard frames == 264705 else { fail("acquired source frame total differs") }
  {
    "clip_count": scalar(40.0),
    "source_frame_count": scalar(frames.to_double()),
    "resampled_frame_count": scalar(resampled.to_double()),
    "all_sha_valid": scalar(1.0),
    "split_equal": scalar(1.0),
    "source_revision_utf8": array(
      [source.length()],
      @utf8.encode(source).to_array().map(b => b.to_int().to_double()),
      dtype="|u1",
    ),
  }
}
