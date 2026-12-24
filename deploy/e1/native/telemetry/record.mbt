///|
// Retain only the latest sample. A gap leaves the last source timestamp
// visible to the reader. Motor fields and error codes come from DDS.
fn record_latest(output : String) -> V raise {
  let path = call(dependency("pathlib"), "Path", [txt(output)])
  let participant = invoke(
    attr(dependency("cyclonedds.domain"), "DomainParticipant"),
    [int(0L)],
  )
  let time = dependency("time")
  protect(
    () => {
      let reader = discover_status_reader(participant)
      while true {
        let samples = iterator(call(reader, "take", [int(64L)]))
        let mut latest = obj_none()
        let mut source = int(0L)
        while step(samples) is Some(sample) {
          let info = attr(sample, "sample_info")
          if truth(attr(info, "valid_data")) {
            let stamp = attr(info, "source_timestamp")
            if same(latest, obj_none()) || truth(op("ge", [stamp, source])) {
              latest = sample
              source = stamp
            }
          }
        }
        if !same(latest, obj_none()) {
          let status = call(dependency("dataclasses"), "asdict", [latest])
          ignore(
            receive_save(
              path,
              fields([
                ("source_ns", invoke(built("str"), [source])),
                (
                  "received_ms",
                  op("floordiv", [call(time, "time_ns", []), int(1000000L)]),
                ),
                (
                  "last_motors",
                  get(get(status, txt("motorstatearray")), txt("motorstates")),
                ),
              ]),
            ),
          )
        }
        ignore(call(time, "sleep", [real(0.02)]))
      }
    },
    () => ignore(call(participant, "__del__", [])),
  )
  obj_none()
}
