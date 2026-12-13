///|
/// A compiled forward graph and its matching VJP share the export manifest.
struct Pair {
  meta : V
  fw : V
  bw : V
}

///|
fn Pair::open(folder : V) -> Pair {
  let meta = folder.file("manifest.json").json()
  let runner = torch("_C").a("_aoti").a("AOTIModelContainerRunnerCuda")
  let load = fn(file) {
    runner.call([
      str(folder.file(file).text()),
      n(1),
      str("cuda:0"),
      str(folder.text()),
    ])
  }
  { meta, fw: load("forward.so"), bw: load("backward.so"), }
}

///|
fn invoke(runner : V, args : Array[V]) -> V {
  let ctx = torch("no_grad").call([])
  ignore(enter(ctx))
  defer leave(ctx)
  runner.m("run", [ls(args)])
}

///|
fn Pair::forward(self : Pair, args : Array[V]) -> V {
  invoke(self.fw, args)
}

///|
fn Pair::backward(self : Pair, outputs : V, gradients : V) -> V {
  let count = self.meta.k("output_count").int()
  let args = outputs.get(slice(Some(count), None)).array()
  args.append(gradients.array())
  let specs = self.meta.k("graphs").k("backward").k("inputs").array()
  align_inputs(args, specs)
  invoke(self.bw, args)
}

///|
fn align_inputs(args : Array[V], specs : Array[V]) -> Unit {
  check(specs.length() == args.length(), "Incorrect number of backward inputs")
  for i, spec in specs {
    let input = args[i]
    let stride = spec.k("stride")
    if !full(input.z("stride")).m("__eq__", [stride]).yes() {
      let x = torch("empty_strided").call([spec.k("shape"), stride], kw={
        "device": input.a("device"),
        "dtype": input.a("dtype"),
      })
      x.run("copy_", [input])
      args[i] = x
    }
  }
}
