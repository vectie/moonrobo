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
fn valid_job_label(value : String) -> Bool {
  value.length() > 0 && value.length() <= 180 && value.trim() == value
}

///|
fn valid_job_source(value : String) -> Bool {
  value is ("Manual" | "Simpler platform" | "Physical T1")
}

///|
fn JobObservation::valid(self : JobObservation) -> Bool {
  [self.reference, self.object, self.route, self.finish].all(valid_job_label) &&
  valid_job_source(self.source) &&
  self.failure_stage is ("" | "pick" | "carry" | "place" | "stop" | "unstarted") &&
  self.completed == (self.failure_stage == "") &&
  self.minutes.is_finite() &&
  self.minutes >= 0.0 &&
  self.interventions >= 0
}

///|
#derive(Eq, FromJson, ToJson)
priv struct PlannedAttempt {
  reference : String
  source : String
}

///|
#derive(Eq, FromJson, ToJson)
priv struct JobPlan {
  name : String
  object : String
  route : String
  finish : String
  attempts : Array[PlannedAttempt]
}

///|
fn JobPlan::valid(self : JobPlan) -> Bool {
  [self.name, self.object, self.route, self.finish].all(valid_job_label) &&
  !self.attempts.is_empty() &&
  self.attempts.all(a => {
    valid_job_label(a.reference) && valid_job_source(a.source)
  })
}

///|
#derive(FromJson, ToJson)
priv struct JobBatch {
  observations : Array[JobObservation]
  plans : Array[JobPlan]?
}

///|
fn decode_job_batch(text : String) -> JobBatch raise {
  let batch : JobBatch = @json.from_json(@json.parse(text))
  let plans = batch.plans.unwrap_or([])
  // A plan must exist before any of its results can be recorded.
  guard batch.observations.is_empty() != plans.is_empty() &&
    batch.observations.all(JobObservation::valid) &&
    plans.all(JobPlan::valid) else {
    fail("Invalid workload observation")
  }
  batch
}

///|
priv struct JobLedger {
  rows : Map[String, JobObservation]
  plans : Map[String, JobPlan]
  assigned : Map[String, (JobPlan, String)]
}

///|
// Validate saved batches and new submissions identically. A retry can only
// reuse the same plan or result. Earlier observations remain unplanned.
fn JobLedger::append(self : JobLedger, batch : JobBatch) -> JobBatch raise {
  let plans = []
  for plan in batch.plans.unwrap_or([]) {
    if self.plans.get(plan.name) is Some(old) {
      guard old == plan else { fail("Plan changed") }
      continue
    }
    for attempt in plan.attempts {
      let id = attempt.reference
      guard !self.assigned.contains(id) && !self.rows.contains(id) else {
        fail("Attempt already exists")
      }
      self.assigned[id] = (plan, attempt.source)
    }
    self.plans[plan.name] = plan
    plans.push(plan)
  }
  let observations = []
  for row in batch.observations {
    if self.rows.get(row.reference) is Some(old) {
      guard old == row else { fail("Observation changed") }
      continue
    }
    if self.assigned.get(row.reference) is Some((plan, source)) {
      guard plan.object == row.object &&
        plan.route == row.route &&
        plan.finish == row.finish &&
        source == row.source else {
        fail("Unexpected observation conditions")
      }
    }
    self.rows[row.reference] = row
    observations.push(row)
  }
  { observations, plans: Some(plans), }
}

///|
// Numbered, create-only batches preserve insertion order and prevent one
// window from replacing observations saved in another window.
fn saved_jobs(dir : String) -> (Int32, JobLedger) raise {
  let ledger = { rows: Map([]), plans: Map([]), assigned: Map([]), }
  guard @fsx.path_exists(dir) else { return (0, ledger) }
  let count = @fsx.read_dir(dir)
    .iter()
    .filter(name => name.has_suffix(".json"))
    .count()
  for i in 0..<count {
    let batch = decode_job_batch(@fsx.read_file_to_string(dir + "/\{i}.json"))
    let fresh = ledger.append(batch)
    guard batch.observations.length() == fresh.observations.length() &&
      batch.plans.unwrap_or([]).length() == fresh.plans.unwrap_or([]).length() else {
      fail("Duplicate saved entry")
    }
  }
  (count, ledger)
}

///|
fn job_observations_response(
  root : String,
  http_method : String,
  body : String,
) -> HostApiResponse {
  let path = job_observations_path()
  let dir = @runtime.robobook_path(root, "runs/job-observations")
  let (next, ledger) = saved_jobs(dir) catch {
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
    let fresh = ledger.append(batch) catch {
      _ =>
        return error_response(
          409, "observation-conflict", path, "Plan or attempt conflicts with an existing entry",
        )
    }
    if !fresh.observations.is_empty() || !fresh.plans.unwrap_or([]).is_empty() {
      try {
        let runs = @runtime.robobook_path(root, "runs")
        if !@fsx.path_exists(runs) {
          @fsx.create_dir(runs)
        }
        if !@fsx.path_exists(dir) {
          @fsx.create_dir(dir)
        }
        @fsx.write_file(
          dir + "/\{next}.json",
          @utf8.encode(Json(fresh).stringify()),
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
  let result : JobBatch = {
    observations: ledger.rows.values().to_array(),
    plans: Some(ledger.plans.values().to_array()),
  }
  json_response(200, Json(result))
}
