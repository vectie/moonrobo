///|
fn run(args : Array[String]) -> Unit raise {
  guard args.length() >= 2 else {
    fail("Specify an E1 command. See deploy/e1/README.md.")
  }
  boot()
  let argv = sequence([])
  for i in 1..<args.length() {
    ignore(call(argv, "append", [txt(args[i])]))
  }
  assign(dependency("sys"), "argv", argv)
  ignore(
    match args[1] {
      "verify-codec" => verify_codec()
      "january_transport" => january_transport_main()
      "e1_status_packets" => e1_status_packets_main()
      "e1_command_packets" => e1_command_packets_main()
      "audit_actor_targets" => audit_actor_targets_main()
      "audit_shadow_hold_effort" => audit_shadow_hold_effort_main()
      "robot_fixture" => robot_fixture_main()
      "receive" => receive_main(camera=args.get(3) == Some("--camera"))
      "observe" => observe_main()
      "preflight" | "arm-opening" => {
        guard args.length() == 3 else {
          fail("expected an output path for \{args[1]}")
        }
        read_live_status(args[2], arm_opening=args[1] == "arm-opening")
      }
      _ => fail("Unknown E1 command")
    },
  )
  ignore(call(attr(dependency("sys"), "stdout"), "flush", []))
}

///|
fn main {
  run(@env.args()) catch {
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
