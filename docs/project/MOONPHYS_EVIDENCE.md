# MoonPhys replacement checks, 2026-12-12

The [CPU and browser guide](../../src/learning_physics/MOONPHYS.md) describes
the supported models. These local checks used MoonPhys 0.2.0 and the
`moonphys.articulation.v1` engine. They did not involve hardware or a remote job.

## Local standing trials

Each report contains a single 0.2 s position-control trial with seed 1
and ten 20 ms control steps. All three completed without falling.
Joint errors measure the response to the commanded pose. They do not
measure agreement with another simulator or long-term stability.

| Model | Keyframe | Joint RMSE in radians | Contact model |
| --- | --- | ---: | --- |
| [Packaged E1](moonphys/e1.json) | default | 0.00663667 | Processed 23-axis scene |
| [Menagerie G1](moonphys/g1.json) | stand | 0.00071729 | 24 convex meshes and 72 support points |
| [Menagerie G1 MJX](moonphys/g1-mjx.json) | home | 0.03020780 | 49 named pairs including 23 ground pairs |

The Menagerie input scenes include `g1.xml` and `g1_mjx.xml` respectively.
The reports pin the wrapper XML, included body model and collision assets.
The [motion verification](moonphys/g1-motion.json) covers a separate G1
model built from the Unitree URDF.

## Live repository verification

After integration, all three short trials reproduced the published
trajectories and model identities, excluding wall-clock timing. The
[two-second verifier](../G1_CPU_PHYSICS.md) ran the three procedural
references and three seeds with both controllers. Each trial ended at the
fall threshold. These open-loop controllers also fell in the historical
MuJoCo runs. Neither engine demonstrated stable standing in this experiment.

| MoonPhys control | Trials | Falls | Steps | Joint RMSE in radians |
| --- | ---: | ---: | ---: | ---: |
| Position targets | 9 | 9 | 559 | 0.09743081 |
| Actuation disabled | 9 | 9 | 162 | 0.38243440 |

Two independent collections produced byte-identical datasets with SHA-256
`648c03f38cde6586196df75861bfbe3717124efdcd98f14d2e03d9200d471036`.
The native reader accepted 198 training, 198 validation and 199 test
windows. It also verified one-step time limits and recorded noisy actions.

With no simulator library configured, `scripts/run_g1_aligned.mbtx`
completed one iteration of the CPU smoke profile on `dance1_subject1.csv`
with the explicit `moonbit-scalar-f64` learner. An empty config selected
LunaGrad for the standard SMC profile and reported the missing worker on
this Mac. The scalar run establishes the command route only.

## Checks

| Entry point | Result |
| --- | --- |
| MoonPhys `articulation/` | Seven solver checks on each of native, JS, Wasm and Wasm GC. The complete MoonPhys workspace including MoonNum passed 134 native tests and 133 per other target. MoonNum's native BLAS differential used the local Accelerate framework. |
| MoonRobo `src/learning_physics/tree/` | Five tests per target including a full inertia tensor, malformed meshes, nested defaults, restricted XML inclusion and read-only torque-model inspection. |
| Native suite below | 24 tests passed including 11 balance and temporal contracts on Menagerie, G1 and E1 stepping, E1 runtime identity, replay export of 35 G1 visual assets and exact next-transition checkpoint restoration on a synthetic clip. |
| Original Noetix CAD | The native suite inspected all 24 axes of `examples/noetix-e1/e1_asm_251028/urdf/e1_asm.urdf`. Each shared body origin was within 5 mm per coordinate of the packaged 23-axis scene with root heights aligned. The read-only runtime rejected stepping. |
| `src/learning_aligned/physics/physics_wbtest.mbt` with `-f 'source*'` | Five shared tests passed using the original G1 scene and local motion CSV. These check four substeps, actuator bounds, randomized context, restore and split training. |
| `src/learning_aligned/cmd` | Native compilation of the 29-joint G1 URDF produced 36 positions, 35 velocities, 29 actions and 24 STL collision hulls. Verification of `dance1_subject1.csv` on the generated scene produced 6,574 frames and 132 reset bins. |
| `src/learning_aligned/usd` | Both the generated G1 scene with original STLs and shipped packed G1 scene exported to USDA. The system `usdchecker` passed both files. |
| `cmd/e1_train`, balance launch, registry, replay, physics CLI | Native warning-as-error checks passed. Learned and sustained balance export scripts passed the same check. The native launcher printed the MoonPhys execution plan. Frozen study inputs for full registry export were unavailable. |
| `ui/rabbita-cockpit` | All four G1 tests passed against the final release JS module. The JS and native tests check the same pelvis position to 1e−7 m after 80 steps on packed meshes. Chrome verified E1, all 35 G1 visual meshes, URDF translation, revert and rotation. The live production build completed with a Vite large-chunk warning for the Rabbita entry. |

The original G1 URDF SHA-256 was
`824ce02c2c1e489aa8dece47a10fe02d1872289c0e6d01ba51abd291e66b7b2c`.
The generated scene was
`a7c192dbc0d64d537166f6454559b125ab3c5c344abe57e7524efc095d977391`.
The packed cockpit fixture used the existing scene
`b9f8b0e0cbfa4a82c125ac330b38e1a8bf4c825252caf2c3d0dffe678ca5f7af`.

## Repeating the focused tests

Use the versioned dependencies and local G1 aligned data and Menagerie
directories. All physics checks use MoonPhys.

```sh
moon test --target all src/learning_physics/tree
moon test --target native src/learning_physics src/learning_replay/producer \
  src/learning_balance/physics src/learning_temporal/physics \
  src/learning_aligned/physics/moonphys_wbtest.mbt \
  src/learning_e1_training/physics_identity_wbtest.mbt
moon test --target native src/learning_aligned/physics/physics_wbtest.mbt -f 'source*'
npm --prefix ui/rabbita-cockpit run test:g1-physics
npm --prefix ui/rabbita-cockpit run build
```

## Remaining dependencies and validation gaps

- The follow-up native suite passed 44 checks including the suspended E1
  model with a single fixed root, G1 forward kinematics and gradients,
  checkpoint restoration, contact handling and recorded state replay.
  The full saved-pose actor experiment requires its own bundle and references.
  Generic welds and external GPU graph authoring are unsupported.
- Five importer tests passed on each of native, JS, Wasm and Wasm GC.
  On the real Menagerie G1 MJX scene, `prepare-model` reported 36 position
  coordinates, 35 velocity coordinates and 29 actions. The offline
  `collide-native` command returned 14 contacts at a base height of 0.6 m.
  Both commands recorded the scene identity and the MoonPhys backend.
  This checks a single pose and does not establish trajectory equivalence.
- The external simulation loader and associated launchers were removed.
  Historical score tables, checkpoints and films keep their original provenance.
- Full E1 vendor qualification still requires the original
  `e1_24dof.xml`, matching URDF, processed dataset and NPZ records.
  These were unavailable. The packaged scene and CAD checks do not
  establish qualification.
- The private checkpoint bundle for the 40-motion policy panel was
  unavailable. No new score is asserted. General MJCF support, torque
  actuators, GPU pipeline parity and simulator equivalence remain unverified.
