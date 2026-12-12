///|
/// A port's USB descriptors are independent of the board ID in its HELLO.
/// Keep only the selected device's VID, PID and product, never a host dump.
priv struct UsbDevice {
  identity : String
  product : String
}

///|
fn usb_id(value : StringView, radix : Int32) -> String raise {
  let id = @string.parse_int(value, radix~)
  guard id >= 0 && id <= 65535 else { fail("Invalid USB descriptor") }
  let hex = id.to_string(radix=16)
  "0000"[hex.length():].to_owned() + hex
}

///|
/// Follow the registry ancestry of the named callout. Adjacent CDC services
/// can belong to different boards, including children of a shared USB hub.
fn ioreg_device(output : String, port : String) -> UsbDevice? raise {
  let stack : Array[(Int32, Map[String, String])] = []
  for line in output.split("\n") {
    if line.find("+-o ") is Some(depth) {
      while stack.last() is Some((parent, _)) && parent >= depth {
        ignore(stack.pop())
      }
      stack.push((depth, {}))
      continue
    }
    guard stack.last() is Some((_, props)) &&
      line.trim_start(chars=" |").split_once(" = ") is Some((key, raw)) else {
      continue
    }
    match key {
      "\"idVendor\"" | "\"idProduct\"" | "\"USB Product Name\"" =>
        props[key.to_owned()] = raw.trim(chars="\"").to_owned()
      "\"IOCalloutDevice\"" =>
        if raw == ("\"" + port + "\"")[:] {
          for (_, parent) in stack.rev_iter() {
            if parent.get("\"idVendor\"") is Some(vid) &&
              parent.get("\"idProduct\"") is Some(pid) {
              return Some({
                identity: usb_id(vid, 10) + ":" + usb_id(pid, 10),
                product: parent.get("\"USB Product Name\"").unwrap_or(""),
              })
            }
          }
          return None
        }
      _ => ()
    }
  }
  None
}

///|
fn udev_device(output : String) -> UsbDevice? raise {
  let props : Map[String, String] = Map([])
  for line in output.split("\n") {
    if line.split_once("=") is Some((key, value)) {
      props[key.to_owned()] = value.to_owned()
    }
  }
  guard props.get("ID_BUS") == Some("usb") &&
    props.get("ID_VENDOR_ID") is Some(vid) &&
    props.get("ID_MODEL_ID") is Some(pid) else {
    return None
  }
  Some({
    identity: usb_id(vid, 16) + ":" + usb_id(pid, 16),
    product: props.get("ID_MODEL").unwrap_or("").replace_all(old="_", new=" "),
  })
}

///|
fn usb_observation(
  device : UsbDevice,
  expected : String,
  revision : String,
) -> Json {
  let expected = expected.trim().to_lower().to_owned()
  let comparable = expected.split_once(":") is Some((vid, pid)) &&
    [vid, pid].all(part => {
      part.length() == 4 &&
      part.to_owned().iter().all(c => c is ('0'..<='9' | 'a'..<='f'))
    })
  let different_build = match device.product {
    "T1 R2" => revision == "R01" || revision == "R1"
    "Robot Console R01" => revision == "R2" || revision == "R1"
    _ => false
  }
  let status = if different_build || (comparable && expected != device.identity) {
    "mismatch"
  } else if comparable {
    "matched"
  } else {
    "observed"
  }
  {
    "event": "usb",
    "status": ToJson::to_json(status),
    "identity": ToJson::to_json(device.identity),
    "product": ToJson::to_json(device.product),
  }
}

///|
/// The existing monitor still validates CDC paths and the board handshake.
/// Lack of an OS metadata provider leaves VID/PID unknown.
async fn inspect_port(input : @console_check.Inventory) -> Json {
  let unknown : Json = { "event": "usb", "status": "unknown" }
  let port = input.port
  if !port.has_prefix("/dev/cu.usbmodem") &&
    !port.has_prefix("/dev/serial/by-id/usb-") {
    return unknown
  }
  if !@fs.path_exists(port) {
    return { "event": "usb", "status": "absent" }
  }
  let device = try {
    if port.has_prefix("/dev/cu.") {
      let (code, out, _) = @process.collect_output("/usr/sbin/ioreg", [
        "-r", "-c", "IOUSBHostDevice", "-l", "-w", "0",
      ])
      if code == 0 {
        ioreg_device(out.text(), port)
      } else {
        None
      }
    } else {
      let (code, out, _) = @process.collect_output("/usr/bin/udevadm", [
        "info",
        "--query=property",
        "--name=" + port,
      ])
      if code == 0 {
        udev_device(out.text())
      } else {
        None
      }
    }
  } catch {
    _ => None
  }
  match device {
    Some(found) => usb_observation(found, input.usb_identity, input.revision)
    None => unknown
  }
}
