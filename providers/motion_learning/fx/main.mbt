///|
fn boot() -> Unit raise {
  @bridge.boot(
    @env.get_env_var("MOONROBO_FX_LIBPYTHON").unwrap_or("libpython3.10.so.1.0"),
    @env.get_env_var("MOONROBO_FX_PYTHON").unwrap_or(""),
  )
}

///|
fn run(args : ArrayView[String]) -> Unit raise {
  boot()
  match args {
    ["compiled_fx_detail", a, b] =>
      println(compiled_fx_detail(read(a), read(b)).stringify(indent=2))
    ["actor_fx_diff", a, b] =>
      println(actor_fx_diff(read(a), read(b)).stringify(indent=2))
    ["actor_fx_diff"] => {
      let root = "output/spark-runtime-20261024/actor-backward-boundaries-20261029-a"
      println(
        actor_fx_diff(
          read(root + "/postgrad-fx-a/recurrent-backward.fx.py"),
          read(root + "/generated-code-a/native-recurrent-backward.fx.txt"),
        ).stringify(indent=2),
      )
    }
    ["actor_reward_contract_audit", output, .. rest] => {
      let runs = match rest {
        [] => "/home/wlc004s/moonrobo/runs"
        [root] => root
        _ => fail("expected output and optional runs root")
      }
      let report = actor_reward_contract_audit(runs)
      ignore(
        call(call(dependency("pathlib"), "Path", [txt(output)]), "write_text", [
          txt(report.stringify(indent=2)),
        ]),
      )
    }
    _ =>
      fail(
        "compiled_fx_detail NATIVE SMC | actor_fx_diff [ORIGINAL NATIVE] | actor_reward_contract_audit OUTPUT [RUNS]",
      )
  }
}

///|
fn main {
  run(@env.args()[1:]) catch {
    @bridge.Dependency(exc) => {
      @bridge.report(exc)
      @env.exit(1)
    }
    cause => {
      println(cause.to_string())
      @env.exit(1)
    }
  }
}
