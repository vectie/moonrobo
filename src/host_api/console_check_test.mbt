///|
test "console checks are read-only even without a registry" {
  let root = "target/no-console-registry"
  let path = "/api/moonrobo/console-checks"
  let response = @host_api.route(root, "GET", path)
  assert_eq(response.status, 200)
  assert_true(response.body.contains("\"checks\": []"))
  assert_true(@host_api.route(root, "POST", path).status >= 400)
}
