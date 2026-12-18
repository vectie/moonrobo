///|
fn next_observation(root : String, request : String) -> String? {
  guard request.split("?after=").collect()
    is ["/api/e1-observation/latest.json", cursor] else {
    return None
  }
  let id = @string.parse_int(cursor) catch { _ => return None }
  guard id >= 1 && id < 2147483647 else { return None }
  Some("\{root}/media/imports/\{id + 1}.json")
}

///|
fn observation_path(root : String, path : String) -> String? {
  guard root != "" &&
    path.split("/").collect() is ["", "api", "e1-observation", name] else {
    return None
  }
  if name == "latest.json" {
    return Some(root + "/latest.json")
  }
  if name == "profile.json" {
    return Some(root + "/depth/profile.json")
  }
  guard name.split(".").collect() is [id, ext] &&
    !id.is_empty() &&
    id.iter().all(c => c is ('0'..<='9')) else {
    return None
  }
  match ext {
    "json" | "jpg" => Some(root + "/media/imports/" + name.to_owned())
    "z16" => Some(root + "/depth/" + name.to_owned())
    _ => None
  }
}

///|
fn trim_trailing_slash(path : String) -> String {
  if path.length() > 1 && path.has_suffix("/") {
    path.trim(chars=['/']).to_owned()
  } else {
    path
  }
}

///|
fn strip_query(path : String) -> String {
  match path.find("?") {
    Some(index) => path[:index].to_owned()
    None => path
  }
}

///|
fn request_path_segments(path : String) -> Array[String]? {
  let clean = strip_query(path).trim(chars=['/']).to_owned()
  if clean == "" {
    return Some(["index.html"])
  }
  let segments : Array[String] = []
  for piece in clean.split("/") {
    let segment = piece.to_owned()
    if segment == "" || segment == "." {
      continue
    }
    if segment == ".." || segment.contains("\\") {
      return None
    }
    segments.push(segment)
  }
  if segments.length() == 0 {
    Some(["index.html"])
  } else {
    Some(segments)
  }
}

///|
pub fn request_has_file_extension(path : String) -> Bool {
  match request_path_segments(path) {
    None => false
    Some(segments) =>
      match segments[segments.length() - 1].find(".") {
        Some(_) => true
        None => false
      }
  }
}

///|
pub fn resolve_static_request_path(ui_root : String, path : String) -> String? {
  let root = effective_static_root(ui_root)
  match request_path_segments(path) {
    None => None
    Some(segments) => Some(root + "/" + segments.join("/"))
  }
}

///|
pub fn resolve_robobook_asset_request_path(
  robobook_root : String,
  path : String,
) -> String? {
  let prefix = "/api/robobook/assets/"
  if !path.has_prefix(prefix) {
    return None
  }
  match request_path_segments(path[prefix.length():].to_owned()) {
    None => None
    Some(segments) =>
      if segments.length() == 0 || segments[0] == "index.html" {
        None
      } else {
        let requested = segments.join("/")
        let root = trim_trailing_slash(robobook_root)
        if requested.has_prefix(root + "/") {
          Some(requested)
        } else if root.has_prefix("/") &&
          ("/" + requested).has_prefix(root + "/") {
          Some("/" + requested)
        } else {
          Some(root + "/" + requested)
        }
      }
  }
}

///|
pub fn fallback_index_path(ui_root : String) -> String {
  effective_static_root(ui_root) + "/index.html"
}

///|
pub fn effective_static_root(ui_root : String) -> String {
  let root = trim_trailing_slash(ui_root)
  let dist_root = root + "/dist"
  if @fsx.path_exists(dist_root + "/index.html") {
    dist_root
  } else {
    root
  }
}

///|
pub fn content_type(path : String) -> String {
  let path = path.to_lower()
  if path.has_suffix(".html") {
    "text/html; charset=utf-8"
  } else if path.has_suffix(".css") {
    "text/css; charset=utf-8"
  } else if path.has_suffix(".js") || path.has_suffix(".mjs") {
    "application/javascript"
  } else if path.has_suffix(".json") {
    "application/json"
  } else if path.has_suffix(".svg") {
    "image/svg+xml"
  } else if path.has_suffix(".png") {
    "image/png"
  } else if path.has_suffix(".jpg") || path.has_suffix(".jpeg") {
    "image/jpeg"
  } else if path.has_suffix(".webp") {
    "image/webp"
  } else if path.has_suffix(".ico") {
    "image/x-icon"
  } else if path.has_suffix(".stl") {
    "model/stl"
  } else if path.has_suffix(".obj") {
    "model/obj"
  } else if path.has_suffix(".dae") {
    "model/vnd.collada+xml"
  } else if path.has_suffix(".glb") {
    "model/gltf-binary"
  } else if path.has_suffix(".gltf") {
    "model/gltf+json"
  } else {
    "application/octet-stream"
  }
}
