# E1 simulation and portable evaluation

The E1 command uses MoonPhys on prepared 23-axis or 24-axis datasets. From the
repository root, invoke `moon run cmd/e1_train --target native -- COMMAND`.
Use `prepare`, `validate-model`, `inspect`, `retarget` and the qualification
commands to prepare and inspect reference data. Keep each dataset's scene,
mesh hashes, motion files and admission records together. Model qualification
binds the MoonPhys version and scene identity. Changing either requires new
evidence. Existing imported scores are historical.

## Compact CPU fitting

```sh
moon run cmd/e1_train --target native -- train --profile scalar \
  --dataset "$DATASET" --iterations 1 --output "$NEW_FILE"
```

This offline diagnostic fits the world, actor and critic using the compact
MoonBit Float64 configuration and the dataset's training split. The new
JSON file contains the report, learned state and optimizer state. Specify a
fresh output file and a positive iteration count. There is no resume,
distributed run, automatic bundle export or hardware authorization.
Configuration reports for larger studies remain available for inspection.
The full [LunaGrad learner](../learning_aligned/LUNAGRAD.md) supports G1.

## Existing LunaKine bundles

```sh
moon run cmd/e1_train --target native -- evaluate-portable \
  --dataset "$DATASET" --bundle "$BUNDLE" --output "$RESULT" --split validation
```

Use `--record-poses DIR --record-workflow true` for local pose and workflow
records. `evaluate-lunakine` additionally requires the matching Ascend library
and model. `shadow-portable`, `shadow-lunakine`, the corresponding shadow
servers and `export-lunakine-reference` consume portable assets. Checkpoints
from the retired tensor trainer cannot be loaded, converted or compared here.
Its production training, benchmark panels, fixed checkpoint probes and
distributed workflows are unavailable. No simulation or shadow run qualifies
an actor for use on a physical robot.

## Validation

Run `moon test --target native src/learning_e1_training` for the bundled
MoonPhys geometry, compact fitting, synthetic digest tampering and portable
actor contracts. Set `MOONROBO_E1_DATASET` to a complete, qualified dataset
to check its actual admission and reports in place of synthetic records.
Licensed horse-step regression also needs `MOONROBO_G1_SCENE` and
`MOONROBO_E1_HORSE_STEP_CSV`. The separate curriculum check requires
`MOONROBO_E1_RETRAIN_DATASET`.
