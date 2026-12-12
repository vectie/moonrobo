# Operator workflow verification · 12 December 2026

This follows the [initial read-only review](READ_ONLY_COCKPIT_20261212.md).
The scope is the [operator workflow](../OPERATOR_WORKFLOW.md), the
production browser assets, the native bench recorder and the packaged
desktop host. No attached Feather, panel observation, physical operation
or training run was used as evidence.

## Results

| Exercise | Observed |
|---|---|
| MoonBit native packages | 199 tests passed across console input, saved checks, simulators, cockpit projection, runtime, product status, gateway, desktop and host APIs. |
| MoonBit JS cockpit | 86 tests passed, including a passive status while a reviewed action is pending, an intervening stage change, a late approval after editing and a cancelled action. |
| JavaScript suite | 158 passed, zero skipped. The six integrations used the native digital trial CLI, the built cockpit, a temporary receipt store and the local G1 research registry. |
| Real production assets | A copy of the E1 example with the local STL assembly rendered 50 geometry instances including 25 collision overlays. The standard seed rendered six visuals from the OBJ and primitives. |
| macOS package | Lepusa strict verification and build passed. Launched the app under a fresh home without the SDK. Checked its bundled localhost service and production assets in Chrome. The automated interaction counts below cover Chrome, not an instrumented WKWebView. |
| Read-only navigation | Both versions recorded zero attempted non-read requests, off-origin requests and page errors. Checked reload, Chinese and English, theme switch, a 390 px viewport, absent and stale snapshot responses, recovery, an unconfirmed attempt, E1 to G1 navigation and empty replay state. |
| T1 evidence | An absent-device inventory test returned a nonzero exit code and reopened as zero samples. The R2 fixture produced two steps to 920 µm and the expected timeout. Reusing a nonce after timeout produced RejectedSequence. |
| E1 evidence | The two archived records remained distinct. The 15 s receive-only pass did not change the 94.853 ms physical stop or qualify takeover. |
| Training | The integration suite checked recorded baselines and candidates across origins, including failures. Focused tests rejected shortened trials, an altered body digest, unbound actors and leaked held-out cases. |
| Workload | One of three scheduled simulated jobs completed. A missed grasp and an interruption remained in the denominator. All three reached the fixture's defined stop. No human-effort estimate was attributed to simulation. |

The test found two separate package issues. The seed had no STL visuals
and the old loader ignored OBJ and primitive visuals. Once the geometry
loaded in a plain directory, the installed copy still lost its OBJ under
the macOS Application Support path. Asset requests now use the path relative
to the selected RoboBook. The native digital-trial test now resolves the
cockpit module instead of matching the initial theme script.

## Effort and timing

Start at **Operate** with a loaded model. The old path for the positive
and negative T1 cases required switching from the cockpit to a terminal,
running two prepared captures and interpreting the terminal state. Returning
to the cockpit adds one more switch. With the built executable and prepared
files, the two CLI processes took 74 ms in one local measurement. This
excludes preparing the negative capture and reading the firmware notes.

The new path takes **two clicks and zero application switches**. Open the
simulator and expand Check console. The scripted path to a visible verdict
and loaded bench status took 245 ms on the E1 copy and 317 ms and 774 ms
in two packaged-host checks. These are individual wall-clock samples with
different work included. They demonstrate reduced navigation. Measuring
human diagnosis time requires an operator study.

## Reproduce

Use the [read-only fixture instructions](READ_ONLY_COCKPIT_20261212.md)
or the [desktop bundle](../DESKTOP_BUNDLE.md) in cockpit-only mode. The
browser check expects an E1 example and an empty G1 registry. It injects
temporary response variants in the browser and aborts any non-read request.
It never changes the served RoboBook. Supply an installed Playwright
module and Chromium. Set CHROME_BIN for an existing Chrome executable.
Set MOONROBO_SEED=1 to require the six-visual packaged fixture.

```sh
moon test --target native src/host_api src/desktop_host src/t1_console_sim \
  src/console_check src/t1_console_usb cmd/t1_console_bench src/desktop_bundle \
  src/robot_console_sim src/product_status src/gateway src/cockpit src/runtime
(cd ui/rabbita-cockpit && moon test --target js main)
node scripts/verify_operator.mjs http://127.0.0.1:5290
```

To include the G1 integrations, point MOONROBO_REFERENCE_HOST at a
separate read-only host serving the existing [research RoboBook](../G1_REFERENCE_PLATFORM.md#reproduce).
The native paths below use the debug build layout.

```sh
moon build --target native cmd/main cmd/digital_trial
npm --prefix ui/rabbita-cockpit run build
bin="$PWD/_build/native/debug/build/vectie/moonrobo/cmd"
export MOONROBO_NATIVE_HOST="$bin/main/main.exe"
export MOONROBO_NATIVE_TRIAL="$bin/digital_trial/digital_trial.exe"
export MOONROBO_BUILD_DIST="$PWD/ui/rabbita-cockpit/dist"
export MOONROBO_TRIAL_JOURNEY_DIR="$(mktemp -d)"
export MOONROBO_REFERENCE_HOST=http://127.0.0.1:5300
(cd ui/rabbita-cockpit && node --test *.test.mjs)
```
