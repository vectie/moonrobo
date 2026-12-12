///|
test "CDC metadata follows the selected macOS service, excluding other devices" {
  let registry =
    #|+-o Hub
    #|  |   "idVendor" = 1
    #|  |   "idProduct" = 1
    #|  +-o First
    #|  | |   "idVendor" = 2
    #|  | |   "idProduct" = 2
    #|  | +-o Interface
    #|  |   "IOCalloutDevice" = "/dev/cu.usbmodem1"
    #|  +-o Second
    #|    |   "idVendor" = 11914
    #|    |   "idProduct" = 10
    #|    |   "USB Product Name" = "T1 R2"
    #|    +-o Interface
    #|      +-o Callout
    #|          "IOCalloutDevice" = "/dev/cu.usbmodem10"
  let result = ioreg_device(registry, "/dev/cu.usbmodem10").unwrap()
  assert_eq(result.identity, "2e8a:000a")
  assert_eq(result.product, "T1 R2")
  assert_true(ioreg_device(registry, "/dev/cu.usbmodem9") is None)
}

///|
test "USB descriptors, declarations and shared protocol builds remain distinct" {
  let result = udev_device(
    "ID_BUS=usb\nID_VENDOR_ID=2e8a\nID_MODEL_ID=000A\nID_MODEL=Robot_Console_R01\n",
  ).unwrap()
  assert_true(
    usb_observation(result, "2E8A:000A", "R01") is { "status": "matched", .. },
  )
  assert_true(
    usb_observation(result, "2e8a:000a", "R2") is { "status": "mismatch", .. },
  )
  assert_true(
    usb_observation(result, "abcd:000a", "R01") is { "status": "mismatch", .. },
  )
  assert_true(
    usb_observation(result, "legacy label", "R01")
    is { "status": "observed", .. },
  )
  assert_true(udev_device("ID_BUS=usb\n") is None)
}
