// Learn more about moon.mod configuration:
// https://docs.moonbitlang.com/en/latest/toolchain/moon/module.html
//
// To add a dependency, run this command in your terminal:
//   moon add moonbitlang/x
//
// Or manually declare it in `import`, for example:
// import {
//   "moonbitlang/x@0.5.9",
// }

name = "vectie/moonrobo"

version = "0.1.1"

readme = "README.mbt.md"

repository = "https://github.com/vectie/moonrobo"

license = "Apache-2.0"

keywords = [ ]

description = "Auditable physical-world interface and operator cockpit for the Moon agent suite"

preferred_target = "native"

import {
  "vectie/lunakine@0.1.0",
  "vectie/moonnum@0.1.0",
  "vectie/moonphys@0.1.0",
  "moonbitlang/async@0.22.11",
  "moonbitlang/x@0.5.9",
  "vectie/moonlib@0.1.24",
}
