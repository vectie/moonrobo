///|
fn test_preflight_inventory_inventory_tests_test_optional_type_identifier_is_preserved_as_unknown(
  v_self : V,
) -> V raise {
  let mut v_ep = obj_none()
  v_ep = call(
    dependency("types"),
    "SimpleNamespace",
    [],
    kw=fields([("topic_name", txt("DCPSPublication")), ("type_id", obj_none())]),
  )
  ignore(
    call(v_self, "assertEqual", [
      preflight_endpoint_summary(v_ep),
      invoke(
        built("dict"),
        [],
        kw=fields([("topic", txt("DCPSPublication")), ("type_id", obj_none())]),
      ),
    ]),
  )
  obj_none()
}

///|
test "InventoryTests optional type identifier is preserved as unknown" {
  boot()
  ignore(
    test_preflight_inventory_inventory_tests_test_optional_type_identifier_is_preserved_as_unknown(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}

///|
fn test_preflight_inventory_inventory_tests_test_advertised_type_identifier_is_kept_exactly(
  v_self : V,
) -> V raise {
  let mut v_ep = obj_none()
  v_ep = call(
    dependency("types"),
    "SimpleNamespace",
    [],
    kw=fields([
      ("topic_name", txt("Robot_Status_Topic")),
      (
        "type_id",
        call(
          dependency("types"),
          "SimpleNamespace",
          [],
          kw=fields([
            ("serialize", callback((_, _) => @bridge.raw(b"\x00\x07\xab"))),
          ]),
        ),
      ),
    ]),
  )
  ignore(
    call(v_self, "assertEqual", [
      preflight_endpoint_summary(v_ep),
      invoke(
        built("dict"),
        [],
        kw=fields([
          ("topic", txt("Robot_Status_Topic")),
          ("type_id", txt("0007ab")),
        ]),
      ),
    ]),
  )
  obj_none()
}

///|
test "InventoryTests advertised type identifier is kept exactly" {
  boot()
  ignore(
    test_preflight_inventory_inventory_tests_test_advertised_type_identifier_is_kept_exactly(
      call(dependency("unittest"), "TestCase", []),
    ),
  )
}
