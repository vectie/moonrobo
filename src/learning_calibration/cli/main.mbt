///|
async fn main {
  let args = @env.args()
  if args.length() == 7 {
    args.insert(2, "moonphys")
  }
  guard args.length() == 8 && args[1] == "noise" else {
    fail(
      "usage: moon run src/learning_calibration/cli -- noise SCENE CONFIG COLLECTION POLICIES OUTPUT",
    )
  }
  println(
    @calibration.calibrate_noise(
      args[2],
      args[3],
      args[4],
      args[5],
      args[6],
      args[7],
    ).stringify(indent=2),
  )
}
