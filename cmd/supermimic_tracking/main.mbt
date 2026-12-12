///|
async fn main {
  let (source, output, candidate) = match @env.args() {
    [_, source, output] => (source, output, None)
    [_, source, output, candidate] => (source, output, Some(candidate))
    _ => fail("usage: supermimic_tracking STOCK_RECORD.npz NEW_REPORT.json [MOONROBO_EVAL.json]")
  }
  let file = @fs.open(source, mode=ReadOnly)
  defer file.close()
  let size = file.size()
  guard file.kind() is Regular && size > 0L && size <= 536870912L else {
    fail("expected a retained stock NPZ recording of at most 512 MiB")
  }
  let members = @artifacts.decode_zip(file.read_exactly_at(size.to_int(), position=0L))
  let stock = score_stock_recording(members)
  let report = match candidate {
    None => stock
    Some(path) => {
      let evaluation = @fs.open(path, mode=ReadOnly)
      defer evaluation.close()
      let extent = evaluation.size()
      guard evaluation.kind() is Regular && extent > 0L && extent <= 4194304L else {
        fail("expected a MoonRobo evaluation report of at most 4 MiB")
      }
      let bytes = evaluation.read_exactly_at(extent.to_int(), position=0L)
      compare_tracking_reports(stock, @json.parse(@utf8.decode(bytes)))
    }
  }
  @fs.write_file(output, @utf8.encode(report.stringify(indent=2) + "\n"), create_mode=CreateNew, sync=Full)
}
