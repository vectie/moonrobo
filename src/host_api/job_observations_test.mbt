///|
fn observed_job(
  reference : String,
  source~ : String = "Manual",
  minutes~ : Double = 1.25,
) -> Json {
  {
    "reference": ToJson::to_json(reference),
    "source": ToJson::to_json(source),
    "minutes": ToJson::to_json(minutes),
    "interventions": 1,
    "object": "cup",
    "route": "shelf to table",
    "finish": "stable on table",
    "failure_stage": "unstarted",
    "completed": false,
  }
}

///|
test "job observations are append only, scoped to this book and idempotent" {
  let root = "target/test-host-observed-jobs"
  prepare_submission_root(root)
  let dir = root + "/runs/job-observations"
  clear_json_files(dir)
  let path = @host_api.job_observations_path()
  let read = () => @host_api.route(root, "GET", path)
  let save = (items : Array[Json]) => {
    @host_api.route_with_body(
      root,
      "POST",
      path,
      Json::object({ "observations": ToJson::to_json(items) }).stringify(),
    )
  }
  assert_true(@json.parse(read().body) is { "observations": [], .. })
  let first = observed_job("scheduled-1")
  let second = observed_job("scheduled-2", source="Physical T1", minutes=0.0)
  assert_eq(save([first, first]).status, 200)
  assert_eq(save([first]).status, 200)
  assert_eq(@fsx.read_dir(dir).length(), 1)
  assert_eq(
    save([second, observed_job("scheduled-1", minutes=4.0)]).status,
    409,
  )
  assert_eq(
    save([second, observed_job("bad", source="T1 simulation")]).status,
    400,
  )
  assert_eq(save([observed_job(" ", minutes=-1.0)]).status, 400)
  assert_eq(@fsx.read_dir(dir).length(), 1)
  assert_eq(save([second]).status, 200)
  assert_true(
    @json.parse(read().body)
    is {
      "observations": [
        { "reference": "scheduled-1", "completed": false, .. },
        { "reference": "scheduled-2", "failure_stage": "unstarted", .. },
      ],
      ..
    },
  )
  assert_false(@fsx.path_exists(root + "/runs/task-executions/0.json"))
  @fsx.write_string_to_file(dir + "/0.json", "truncated")
  assert_eq(read().status, 500)
  assert_eq(save([first]).status, 500)
  clear_json_files(dir)
}

///|
test "prospective plans bind conditions and references before observed outcomes" {
  let root = "target/test-host-planned-jobs"
  prepare_submission_root(root)
  let dir = root + "/runs/job-observations"
  clear_json_files(dir)
  let path = @host_api.job_observations_path()
  let read = () => @host_api.route(root, "GET", path)
  let save = (batch : Json) => {
    @host_api.route_with_body(root, "POST", path, batch.stringify()).status
  }
  let plan : Json = {
    "name": "cup delivery",
    "object": "cup",
    "route": "shelf to table",
    "finish": "stable on table",
    "attempts": [
      { "reference": "m1", "source": "Manual" },
      { "reference": "t1", "source": "Physical T1" },
    ],
  }
  let schedule : Json = { "observations": [], "plans": [plan] }
  let manual = observed_job("m1")
  let physical = observed_job("t1", source="Physical T1")
  assert_eq(save({ "observations": [manual], "plans": [plan] }), 400)
  assert_eq(save(schedule), 200)
  assert_eq(save(schedule), 200)
  assert_eq(@fsx.read_dir(dir).length(), 1)
  assert_true(
    @json.parse(read().body)
    is {
      "observations": [],
      "plans": [{ "name": "cup delivery", "attempts": [_, _], .. }],
      ..
    },
  )
  assert_eq(save({ "observations": [manual, observed_job("t1")] }), 409)
  assert_eq(
    save({
      "observations": [
        {
          "reference": "m1",
          "source": "Manual",
          "minutes": 3,
          "interventions": 0,
          "object": "plate",
          "route": "shelf to table",
          "finish": "stable on table",
          "failure_stage": "",
          "completed": true,
        },
      ],
    }),
    409,
  )
  assert_eq(@fsx.read_dir(dir).length(), 1)
  assert_eq(save({ "observations": [physical, manual] }), 200)
  assert_eq(save({ "observations": [physical] }), 200)
  assert_eq(save(schedule), 200)
  assert_eq(@fsx.read_dir(dir).length(), 2)
  assert_true(
    @json.parse(read().body)
    is {
      "plans": [_],
      "observations": [
        { "reference": "t1", "failure_stage": "unstarted", .. },
        { "reference": "m1", .. },
      ],
      ..
    },
  )
  assert_eq(save({ "observations": [observed_job("legacy")] }), 200)
  for
    (name, id) in [
      ("another plan", "legacy"),
      ("another plan", "m1"),
      ("cup delivery", "m2"),
    ] {
    assert_eq(
      save({
        "observations": [],
        "plans": [
          {
            "name": ToJson::to_json(name),
            "object": "cup",
            "route": "shelf to table",
            "finish": "stable on table",
            "attempts": [
              { "reference": ToJson::to_json(id), "source": "Manual" },
            ],
          },
        ],
      }),
      409,
    )
  }
  assert_eq(@fsx.read_dir(dir).length(), 3)
  clear_json_files(dir)
}
