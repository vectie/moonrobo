///|
pub fn request(args : Array[String]) -> V raise {
  match args[1] {
    "receive" =>
      match args[2:] {
        [_] => receive_main(camera=false)
        [_, "--camera"] => receive_main(camera=true)
        [_, "--stream", link] => receive_main(camera=false, stream=link)
        [_, "--camera", "--stream", link] =>
          receive_main(camera=true, stream=link)
        _ => fail("expected receive DIR [--camera] [--stream INTERFACE]")
      }
    "record" => {
      guard args.length() == 3 else { fail("expected record OUTPUT_JSON") }
      record_latest(args[2])
    }
    "observe" => observe_main()
    "preflight" | "arm-opening" => {
      guard args.length() == 3 else {
        fail("expected an output path for \{args[1]}")
      }
      if args[1] == "arm-opening" {
        read_local_opening(args[2])
      } else {
        read_live_status(args[2])
      }
    }
    _ => fail("Unknown E1 telemetry command")
  }
}

///|
fn run(
  args : Array[String],
  dispatch : (Array[String]) -> V raise,
) -> Unit raise {
  guard args.length() >= 2 else {
    fail("Specify an E1 command. See deploy/e1/README.md.")
  }
  boot()
  let argv = sequence([])
  for i in 1..<args.length() {
    ignore(call(argv, "append", [txt(args[i])]))
  }
  assign(dependency("sys"), "argv", argv)
  ignore(dispatch(args))
  ignore(call(attr(dependency("sys"), "stdout"), "flush", []))
}

///|
pub fn launch(dispatch : (Array[String]) -> V raise) -> Unit {
  run(@env.args(), dispatch) catch {
    @bridge.Dependency(exc) => {
      @bridge.report(exc)
      @env.exit(1)
    }
    cause => {
      println(cause.to_string())
      @env.exit(1)
    }
  }
}
