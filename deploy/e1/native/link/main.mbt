///|
// The ELF link contains the status reader only. No motor
// publisher, actuator profile, gait, gesture or policy model is linked.
fn main {
  @telemetry.launch(@telemetry.request)
}
