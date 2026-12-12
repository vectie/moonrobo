# MoonPhys CPU and G1 browser simulation

MoonRobo pins `vectie/moonphys@0.2.0`. The CPU evaluator and the aligned
learner, E1 training command, learned and sustained balance exports
use `moonphys`. The G1 browser lab builds `cmd/g1_physics` with the same
MoonBit solver. A simulator library path is rejected before execution.

## Running locally

From MoonRobo, use the shipped E1 scene for a 10-step CPU check.

```sh
moon run --target native src/learning_physics/cli -- \
  --scene ui/rabbita-cockpit/public/e1/assets/scene.xml \
  --experiment src/learning_physics/e1-smoke.json \
  --output target/moonphys-e1
```

The report names the backend and contains SHA-256 digests for the scene,
its included model and each collision mesh. Packed cockpit meshes are quantized and have
separate identities from the original binary STL files.

With a local copy of the Unitree G1 Menagerie assets, run the two standing
tests below. Both use the native CPU solver. The MJX filename identifies
an input format and does not require an MJX installation.

```sh
moon run --target native src/learning_physics/cli -- \
  --scene target/mujoco_menagerie/unitree_g1/scene.xml \
  --experiment src/learning_physics/g1-smoke.json \
  --output target/moonphys-g1
moon run --target native src/learning_physics/cli -- \
  --scene target/mujoco_menagerie/unitree_g1/scene_mjx.xml \
  --experiment src/learning_physics/g1-mjx-smoke.json \
  --output target/moonphys-g1-mjx
```

For G1, `src/learning_aligned/cmd -- compile --description DIR` reads
`g1_29dof_rev_1_0.urdf` and its local STL files. It writes the robot,
position-servo scene and compilation receipt in DIR. Use a writable
working copy. The neutral G1 asset stores the free root at height zero.
Initialize it from a reference frame or set a valid standing height
before stepping. The E1 fixture has an elevated initial pose.

```sh
moon run --target native src/learning_aligned/cmd -- convert-usd \
  --mjcf ui/rabbita-cockpit/public/heldout/g1-model/scene.xml \
  --usd-output target/g1-moonphys.usda
```

The output must be new. The exporter writes a Z-up UsdPhysics articulation
with local meshes, inertias, collision shapes, fixed and revolute joints,
and a provenance receipt. It supports explicit colors and omits textures.
The receipt records what the converter itself performed. Running a separate
OpenUSD validation command does not alter that receipt.

## Supported inputs and evidence limits

- `tree/` reads a degree or radian MJCF scene with one floating root,
  fixed children or one hinge per child, and direct position servos.
  The native reader resolves one sibling XML by filename. It supports
  nested defaults for the tested G1 models, inherited control ranges,
  damping ratios, explicit inertias and single-primitive mass inference.
  URDF conversion accepts fixed and revolute joints and uses Jacobi
  rotations for full inertia tensors.
- `Runtime::inspect_description` compares link frames in vendor MJCF or
  URDF with explicit inertias. It omits geometry and actuators and blocks
  stepping. The original Noetix assembly declares zero effort. A processed
  scene with calibrated servos is required for dynamics.
- Mesh contacts use convex support maps over local vertices. Sphere and
  convex contacts can interact between nonadjacent links. Boxes and
  cylinders supply sampled ground contacts. The model uses a horizontal
  plane, sliding friction, joint stops and fixed time steps. Named contacts
  support capsule, sphere and box pairs and plane support. Contact
  dimensions 1 and 3 select normal-only or sliding friction. Position
  projection resolves penetration separately from velocity impulses.
  Full per-geometry masks, concave contacts, multi-file include trees,
  plugins, tendons, arbitrary vendor actuators and general equality constraints
  are outside this model.
- Native state and checkpoint formats identify MoonPhys separately. The
  model seal covers simulation inputs. Replay export hashes its visual
  assets separately. Browser trajectory changes are expected relative to
  old MuJoCo or APIC experiments. Archived recordings retain their original
  engine names. Their checkpoints cannot be resumed on MoonPhys.
- The E1 suspended simulator requires a rigid weld at the root's initial
  pose. Use `<equality><weld body1="base_link"/></equality>` for that
  model. A relative pose, soft constraint settings, multiple constraints
  and welding a non-root body are rejected.
- Native offline tools accept source MJCF and bind descriptors to the
  loaded scene. See [model preparation](../learning_aligned/producer_native/model/README.md)
  and [contact queries](../learning_aligned/producer_native/narrowphase/collision_native/README.md).
  External graph capture and binary simulator model replay are unsupported.

See the [validation notes](../../docs/project/MOONPHYS_EVIDENCE.md).
