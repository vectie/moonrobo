///|
fn CriticTrace::new(rows : Int32) -> CriticTrace raise {
  guard rows > 0 && rows <= 256 else {
    fail("critic trace row bound is 1..256")
  }
  {
    rows,
    records: [],
    adam_metadata: [],
    used_values: 0,
    completed_steps: 0,
    phase: New,
    norm_count: 0.0,
    norm_epsilon: 0.0,
  }
}

///|
fn CriticTrace::finish(self : CriticTrace) -> Unit raise {
  guard self.phase == Complete &&
    self.completed_steps == 20 &&
    self.records.length() == 251 &&
    self.adam_metadata.length() == 40 &&
    self.used_values <= 1048576 else {
    fail("critic trace incomplete or exceeds fixed bounds")
  }
}
