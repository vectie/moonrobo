///|
using @host {
  type V,
  v,
  global_value,
  undef,
  call,
  invoke,
  make,
  put,
  obj,
  sequence,
  absent,
}

///|
fn download_evidence(document : V, filename : V, value : V) -> V {
  let url : V = call(global_value("URL"), "createObjectURL", [
    make(global_value("Blob"), [
      sequence([call(global_value("JSON"), "stringify", [value, absent, v(2)])]),
      obj([("type", v("application/json"))]),
    ]),
  ])
  let link : V = call(document, "createElement", [v("a")])
  put(link, "href", url) |> ignore
  put(link, "download", filename) |> ignore
  call(link, "click", []) |> ignore
  invoke(global_value("setTimeout"), [
    v(() => call(global_value("URL"), "revokeObjectURL", [url])),
    v(1000),
  ])
  |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  obj([("downloadEvidence", v(download_evidence))])
}
