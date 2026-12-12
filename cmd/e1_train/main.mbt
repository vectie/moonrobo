///|
fn option(args : Array[String], name : String) -> String? raise {
  let indices = []
  for i, value in args {
    if value == name {
      indices.push(i)
    }
  }
  guard indices.length() <= 1 else { fail("duplicate option: " + name) }
  match indices.get(0) {
    None => None
    Some(i) => {
      guard args.get(i + 1) is Some(value) && !value.has_prefix("--") else {
        fail("missing option value: " + name)
      }
      Some(value)
    }
  }
}

///|
fn required(args : Array[String], name : String) -> String raise {
  guard option(args, name) is Some(value) else { fail("required: " + name) }
  value
}

///|
async fn main {
  let args = @env.args()
  guard args.length() >= 2 else {
    fail(
      "usage: e1-train <train|prepare|prepare-bones-supplement|prepare-qualified|prepare-locomotion|prepare-moving-locomotion|validate-model|config|export-lunakine-reference|shadow-lunakine|shadow-portable|serve-shadow-lunakine|serve-shadow-portable|evaluate-lunakine|evaluate-portable|orientation-panel|orientation-controls|arm-ik-study|inspect|retarget> [--option VALUE]",
    )
  }
  let command = args[1]
  guard ![
    "export", "export-lunakine", "compare-lunakine", "evaluate", "benchmark", "benchmark-panel",
    "compare-panel", "trace-panel", "heldout-panel",
  ].contains(command) else {
    fail(
      "E1 tensor checkpoint conversion is retired. Use an existing LunaKine bundle with evaluate-portable or evaluate-lunakine.",
    )
  }
  if command == "train" {
    guard args.length() == 10 && option(args, "--profile") == Some("scalar") else {
      fail(
        "E1 supports train --profile scalar --dataset DIR --iterations N --output NEW_FILE only",
      )
    }
    let report = @e1.train_scalar(
      required(args, "--dataset"),
      required(args, "--output"),
      @string.parse_int(required(args, "--iterations")),
    )
    println(report.stringify())
    return
  }
  guard option(args, "--library").unwrap_or("moonphys") == "moonphys" else {
    fail("E1 simulation requires MoonPhys")
  }
  let allowed = [
    "--lab-assets", "--output", "--joints", "--profile", "--dataset", "--library",
    "--config", "--iterations", "--device", "--resume", "--checkpoint", "--actor",
    "--split", "--clip-indices", "--g1-scene", "--g1-csv", "--fps", "--model-validation",
    "--g1-directory", "--diagnostic", "--evaluate-every", "--training-dataset", "--initialize-from",
    "--panel", "--comparison-actor", "--panel-bind", "--selection", "--record-poses",
    "--record-workflow", "--recorded", "--arm-orientation", "--record-references",
    "--geometry", "--cases", "--controls", "--bones-directory", "--bundle", "--ascend-library",
    "--model", "--task-bind", "--clip-id",
  ]
  for i = 2; i < args.length(); i = i + 2 {
    guard allowed.contains(args[i]) && args.get(i + 1) is Some(_) else {
      fail("unknown or incomplete E1 argument: " + args[i])
    }
  }
  let arms : @e1.ArmOrientation = match option(args, "--arm-orientation") {
    None | Some("original") => Original
    Some("shoulders") => Shoulders
    Some("elbows") => Elbows
    Some("both") => ShouldersAndElbows
    Some("arms-only") => ArmsOnly
    Some("arms-guarded") => ArmsGuarded
    _ =>
      fail(
        "--arm-orientation expects original, shoulders, elbows, both, arms-only or arms-guarded",
      )
  }
  let result = match command {
    "policy-tracking-study" =>
      @e1.policy_tracking_study(
        required(args, "--dataset"),
        option(args, "--library").unwrap_or("moonphys"),
        required(args, "--cases"),
        required(args, "--recorded"),
        required(args, "--output"),
      )
    "prepare-reembodied" =>
      @e1.prepare_reembodied(
        required(args, "--training-dataset"),
        required(args, "--dataset"),
        required(args, "--lab-assets"),
        option(args, "--library").unwrap_or("moonphys"),
        required(args, "--g1-directory"),
        required(args, "--bones-directory"),
        required(args, "--g1-scene"),
        required(args, "--model-validation"),
        required(args, "--output"),
      )
    "prepare-arm-finetune" =>
      @e1.prepare_arm_finetune(
        required(args, "--training-dataset"),
        option(args, "--library").unwrap_or("moonphys"),
        required(args, "--g1-directory"),
        required(args, "--bones-directory"),
        required(args, "--g1-scene"),
        required(args, "--output"),
      )
    "arm-ik-study" =>
      @e1.arm_ik_study(
        required(args, "--training-dataset"),
        option(args, "--library").unwrap_or("moonphys"),
        required(args, "--cases"),
        required(args, "--recorded"),
        required(args, "--geometry"),
        required(args, "--panel"),
        required(args, "--output"),
      )
    "orientation-controls" =>
      @e1.orientation_controls(
        required(args, "--training-dataset"),
        option(args, "--library").unwrap_or("moonphys"),
        required(args, "--geometry"),
        required(args, "--recorded"),
        required(args, "--cases"),
        required(args, "--controls"),
        required(args, "--output"),
      )
    "orientation-panel" =>
      @e1.orientation_panel(
        required(args, "--training-dataset"),
        option(args, "--library").unwrap_or("moonphys"),
        required(args, "--g1-scene"),
        required(args, "--g1-directory"),
        required(args, "--panel"),
        required(args, "--recorded"),
        required(args, "--output"),
      )
    "prepare-bones-supplement" =>
      @e1.prepare_bones_supplement(
        required(args, "--dataset"),
        option(args, "--library").unwrap_or("moonphys"),
        required(args, "--g1-directory"),
        required(args, "--g1-scene"),
        required(args, "--selection"),
        required(args, "--panel"),
        required(args, "--output"),
      )
    "prepare-qualified" | "prepare-locomotion" | "prepare-moving-locomotion" =>
      @e1.prepare_qualified(
        required(args, "--dataset"),
        if command == "prepare-qualified" {
          required(args, "--lab-assets")
        } else {
          ""
        },
        option(args, "--library").unwrap_or("moonphys"),
        required(args, "--model-validation"),
        required(args, "--g1-directory"),
        required(args, "--g1-scene"),
        required(args, "--output"),
        locomotion=command != "prepare-qualified",
        moving=command == "prepare-moving-locomotion",
      )
    "validate-model" =>
      @e1.validate_model(
        required(args, "--lab-assets"),
        option(args, "--library").unwrap_or("moonphys"),
        required(args, "--dataset"),
        required(args, "--output"),
      ) catch {
        @sim.PhysicsError::Invalid(message) => fail(message)
        error => raise error
      }
    "prepare" =>
      @e1.prepare(
        required(args, "--lab-assets"),
        required(args, "--output"),
        joints=@string.parse_int(option(args, "--joints").unwrap_or("23")),
      )
    "config" => {
      let config = match option(args, "--profile").unwrap_or("smoke") {
        "smoke" => @e1.Config::smoke()
        "training" => @e1.Config::training()
        "method-gate" => @e1.Config::method_gate()
        _ => fail("config profile must be smoke, method-gate or training")
      }
      let value = Json(config)
      @fs.write_file(
        required(args, "--output"),
        @utf8.encode(value.stringify(indent=2)),
        create_mode=CreateNew,
      )
      value
    }
    "inspect" => Json(@e1.open_dataset(required(args, "--dataset")))
    "retarget" =>
      @e1.retarget_file(
        required(args, "--dataset"),
        option(args, "--library").unwrap_or("moonphys"),
        required(args, "--g1-scene"),
        required(args, "--g1-csv"),
        @string.parse_double(required(args, "--fps")),
        required(args, "--output"),
        arms~,
        legacy_positional=false,
      )
    "serve-shadow-lunakine" | "serve-shadow-portable" => {
      let actor = if command == "serve-shadow-lunakine" {
        @e1.load_lunakine_actor(
          required(args, "--bundle"),
          required(args, "--ascend-library"),
          required(args, "--model"),
        )
      } else {
        @e1.load_portable_reference(required(args, "--bundle"))
      }
      @e1.serve_actor_shadow(
        actor,
        required(args, "--recorded"),
        required(args, "--task-bind"),
      )
      Json::null()
    }
    "shadow-lunakine" | "shadow-portable" => {
      let actor = if command == "shadow-lunakine" {
        @e1.load_lunakine_actor(
          required(args, "--bundle"),
          required(args, "--ascend-library"),
          required(args, "--model"),
        )
      } else {
        @e1.load_portable_reference(required(args, "--bundle"))
      }
      @e1.replay_deployed_actor(
        actor,
        required(args, "--recorded"),
        required(args, "--output"),
      )
    }
    "evaluate-lunakine" | "evaluate-portable" => {
      let actor = if command == "evaluate-lunakine" {
        @e1.load_lunakine_actor(
          required(args, "--bundle"),
          required(args, "--ascend-library"),
          required(args, "--model"),
        )
      } else {
        @e1.load_portable_reference(required(args, "--bundle"))
      }
      @e1.evaluate_deployed_actor(
        actor,
        required(args, "--dataset"),
        option(args, "--library").unwrap_or("moonphys"),
        required(args, "--output"),
        backend=if command == "evaluate-lunakine" {
          "lunakine-ascend"
        } else {
          "portable-reference"
        },
        split=option(args, "--split").unwrap_or("validation"),
        clip_indices?=option(args, "--clip-indices").map(s => {
          @json.from_json(@json.parse(s))
        }),
        record_poses?=option(args, "--record-poses"),
        record_workflow=option(args, "--record-workflow") == Some("true"),
      )
    }
    "export-lunakine-reference" =>
      @e1.export_lunakine_reference(
        required(args, "--dataset"),
        required(args, "--bundle"),
        required(args, "--clip-id"),
        required(args, "--output"),
        split=option(args, "--split").unwrap_or("validation"),
      )
    _ => fail("unknown E1 command: " + command)
  }

  println(result.stringify())
}
