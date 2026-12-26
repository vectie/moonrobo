///|
#derive(FromJson, ToJson)
priv struct Job {
  schema : String
  factory_id : String
  product_id : String
  revision : String
  board_mm : Array[Double]
  payload_kg : Double
  cases : Array[Scenario]
}

///|
#derive(FromJson, ToJson)
priv struct Scenario {
  id : String
  platform : String
  layout : String
  wrist_mm : Int32
  pick_mm : Array[Double]
  place_mm : Array[Double]
  yaw_deg : Double
}

///|
fn valid_xyz(mm : Array[Double]) -> Bool {
  mm.length() == 3 && mm.all(n => n.abs() <= 5000)
}

///|
fn decode(data : Json) -> Job raise {
  let job : Job = @json.from_json(data)
  guard @json.to_json(job) is Object(canonical) && data is Object(fields) else {
    fail("Expected a job")
  }
  if fields.get("population") is Some(population) {
    guard population is String("bare" | "populated") else {
      fail("Invalid population")
    }
    canonical["population"] = population
  }
  guard canonical == fields else { fail("Unexpected or lossy job input") }
  guard job.schema == "moonsuite.factory.job.v1" &&
    job.factory_id == "factory-01" &&
    (
      (job.product_id == "t2-compute" && job.revision == "rev-n") ||
      (job.product_id == "robot-console" && job.revision == "r01")
    ) else {
    fail("Unsupported Factory 01 revision")
  }
  let footprint : Array[Double] = if job.product_id == "t2-compute" {
    [122, 111.5, 1.6]
  } else {
    [84, 63, 1.6]
  }
  guard job.board_mm == footprint &&
    job.payload_kg > 0 &&
    job.payload_kg <= 100 &&
    job.cases.length() is (1..<=64) else {
    fail("Invalid board, payload, or number of cases")
  }
  let ids = Set([])
  for c in job.cases {
    guard c.id.trim().length() is (1..<=100) &&
      !ids.contains(c.id) &&
      c.layout is ("standard" | "near") &&
      valid_xyz(c.pick_mm) &&
      valid_xyz(c.place_mm) &&
      c.yaw_deg.abs() <= 180 &&
      (match c.platform {
        "manual" | "dedicated" | "fixed-arm" => c.wrist_mm == 0
        "t1" => c.wrist_mm is (66 | 110)
        _ => false
      }) else {
      fail("Invalid or duplicate case \{c.id}")
    }
    ids.insert(c.id)
  }
  job
}

///|
fn metres(mm : Array[Double]) -> @geo.Vec3 {
  @geo.vec3(mm[0], mm[1], mm[2]).scale(0.001)
}

///|
fn rad(deg : Double) -> Double {
  deg * @math.PI / 180.0
}

///|
fn deg(radians : Double) -> Double {
  radians * 180.0 / @math.PI
}
