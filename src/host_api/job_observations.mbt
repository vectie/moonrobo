///|
/// Local observations are operator reports and never execution receipts.
pub fn job_observations_path() -> String {
  "/api/moonrobo/job-observations"
}

///|
#derive(Eq, ToJson, FromJson)
priv struct JobObservation {
  reference : String
  source : String
  object : String
  route : String
  finish : String
  failure_stage : String
  completed : Bool
  minutes : Double
  interventions : Int32
}

///|
fn JobObservation::valid(self : JobObservation) -> Bool {
  [self.reference, self.object, self.route, self.finish].all(value => {
    value.length() > 0 && value.length() <= 180 && value.trim() == value
  }) &&
  self.source is ("Manual" | "Simpler platform" | "Physical T1") &&
  self.failure_stage is ("" | "pick" | "carry" | "place" | "stop" | "unstarted") &&
  self.completed == (self.failure_stage == "") &&
  self.minutes.is_finite() &&
  self.minutes >= 0.0 &&
  self.interventions >= 0
}

///|
#derive(FromJson, ToJson)
priv struct JobBatch {
  observations : Array[JobObservation]
}

///|
fn decode_job_batch(text : String) -> JobBatch raise {
  let batch : JobBatch = @json.from_json(@json.parse(text))
  guard !batch.observations.is_empty() &&
    batch.observations.all(JobObservation::valid) else {
    fail("Invalid workload observation")
  }
  batch
}

///|
// Numbered, create-only batches preserve insertion order and prevent one
// window from replacing observations saved in another window.
fn saved_jobs(dir : String) -> (Int32, Map[String, JobObservation]) raise {
  let rows : Map[String, JobObservation] = Map([])
  guard @fsx.path_exists(dir) else { return (0, rows) }
  let count = @fsx.read_dir(dir)
    .iter()
    .filter(name => name.has_suffix(".json"))
    .count()
  for i in 0..<count {
    let batch = decode_job_batch(@fsx.read_file_to_string(dir + "/\{i}.json"))
    for row in batch.observations {
      guard !rows.contains(row.reference) else { fail("Duplicate observation") }
      rows[row.reference] = row
    }
  }
  (count, rows)
}

///|
fn job_observations_response(
  root : String,
  http_method : String,
  body : String,
) -> HostApiResponse {
  let path = job_observations_path()
  let dir = @runtime.robobook_path(root, "runs/job-observations")
  let (next, rows) = saved_jobs(dir) catch {
    _ =>
      return error_response(
        500, "observations-unavailable", path, "Check the saved workload records",
      )
  }
  if http_method == "POST" {
    let batch = decode_job_batch(body) catch {
      _ =>
        return error_response(
          400, "invalid-observation", path, "Check the attempt, conditions and workload",
        )
    }
    guard @runtime.load_robobook(root) is Ok(_) else {
      return error_response(
        409, "missing-robobook", path, "Open a RoboBook to save observations",
      )
    }
    let fresh : Array[JobObservation] = []
    for row in batch.observations {
      match rows.get(row.reference) {
        Some(old) if old != row =>
          return error_response(
            409, "observation-conflict", path, "An attempt reference already has different observations",
          )
        Some(_) => ()
        None => {
          rows[row.reference] = row
          fresh.push(row)
        }
      }
    }
    if !fresh.is_empty() {
      try {
        let runs = @runtime.robobook_path(root, "runs")
        if !@fsx.path_exists(runs) {
          @fsx.create_dir(runs)
        }
        if !@fsx.path_exists(dir) {
          @fsx.create_dir(dir)
        }
        let record : JobBatch = { observations: fresh, }
        @fsx.write_file(
          dir + "/\{next}.json",
          @utf8.encode(Json(record).stringify()),
          create_mode=CreateNew,
          sync=Data,
        )
      } catch {
        _ =>
          return error_response(
            500, "save-observations", path, "Refresh saved attempts and retry",
          )
      }
    }
  }
  let result : JobBatch = { observations: rows.values().to_array(), }
  json_response(200, Json(result))
}
