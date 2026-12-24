///|
fn main {
  @telemetry.launch(args => {
    match args[1] {
      "verify-codec" => verify_codec()
      "january_transport" => january_transport_main()
      "e1_status_packets" => e1_status_packets_main()
      "e1_command_packets" => e1_command_packets_main()
      "audit_actor_targets" => audit_actor_targets_main()
      "audit_shadow_hold_effort" => audit_shadow_hold_effort_main()
      "robot_fixture" => robot_fixture_main()
      _ => @telemetry.request(args)
    }
  })
}
