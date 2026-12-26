# Factory 01 motion screen

MoonRobo can test a MoonLink transfer job against the Factory 01 deck offline.
The result is a design comparison for MoonProj. It cannot command a robot,
authorize a build, or verify production throughput.

## Run it

From a MoonRobo checkout with the normal MoonBit workspace dependencies, use
an absolute path to the job. MoonLink includes a two-case example and generates
the full experiment from its process and workcell records.

```sh
moon run cmd/factory_motion --target native -- "$PWD/../moonlink/contracts/factory/job.example.json"
moon test src/factory_motion cmd/factory_motion --target native
```

The native command reads one local file and writes one JSON object on stdout.
The library entry point is `@factory_motion.evaluate(job)`. Invalid input raises
an error and the command exits with status 1. A valid job with blocked cases
succeeds and reports them individually. The command limits input to 262,144
characters and rejects duplicate JSON keys.

```json
{
  "schema":"moonsuite.factory.job.v1",
  "factory_id":"factory-01",
  "product_id":"t2-compute",
  "revision":"rev-n",
  "board_mm":[122,111.5,1.6],
  "population":"bare",
  "payload_kg":1,
  "cases":[
    {"id":"t1-near-66","platform":"t1","layout":"near","wrist_mm":66,
     "pick_mm":[200,270,800],"place_mm":[340,110,800],"yaw_deg":30}
  ]
}
```

- Supported boards are T2 Compute Rev N (122 × 111.5 × 1.6 mm) and
  `robot-console` revision `r01` (84 × 63 × 1.6 mm). Only the board moves.
  `payload_kg` is the assumed load at the tool in (0, 100] kg. The 1 kg
  stress case does not establish either board's actual mass.
- `population` defaults to `bare`. A populated board returns
  `pickup_unverified` for every platform. The centered 24 mm cup overlaps
  the allocated T2 J5 header and the R01 component area needs review. No
  sealing surface, suction capacity, or component fit is proven.
- Supply 1–64 unique case IDs and `standard` or `near` layout labels.
  The explicit positions drive the calculation. For tray disturbance, send
  another case with the pick shifted by [25, −15, 0] mm and its own ID.
  Coordinates are board-top centres in millimetres forward, left and up from
  the floor, each bounded to ±5,000. Tool yaw spans ±180°. The board remains
  aligned with the deck. Set `wrist_mm` to 110 or 66 for T1 and 0 otherwise.

## Interpret a result

The `moonsuite.factory.motion.v1` report carries the input revision, load,
board, method and ordered case echoes. Each `screen_pass` requires all 49
samples, positive modeled clearance and a load ratio at most one. The nominal
path lifts 45 mm above the higher endpoint, transfers horizontally and lowers.
The empty return retraces the same poses. Each leg uses 16 intervals. Corner
angles are diagnostic snapshots. They omit intermediate poses and all control
data.

| Output | Interpretation |
| --- | --- |
| `reason` | `station_interference` blocks an invalid layout before motion. Other failures include `pickup_unverified`, `reach`, `travel`, `joint_limit`, `ik_no_solution`, `path_discontinuity`, `collision` and `load_limit`. |
| `cycle_s` | Estimated pick/return time including dwell. Zero on failure. Assembly, inspection, setup and fault handling belong to the process model. |
| `clearance_mm`, `limiting_pair` | Minimum sampled moving-body or installed-station gap. Negative values indicate overlap. Empty pair means no gap was evaluated. |
| `peak_nm` | Largest absolute T1 joint moment or fixed-arm base overturning moment. These are different physical quantities. Ignore when `peak_applicable` is false. |
| `load_ratio` | Worst assumed load divided by capacity, including the T1 static factor. Zero with no evaluated load carries no evidence. |
| `min_joint_margin_deg`, `limiting_joint` | Distance to the closest rotary bound. An empty joint means inapplicable. Zero with a joint name means the chosen trajectory touches the bound. |
| `samples_reached`, `joint_peaks_nm`, `corner_deg` | On failure, these and any residuals or moments cover only the evaluated prefix. |

The station uses the agreed MoonMold deck, mount, inspection plate, camera,
feeder, tray and nest envelopes in `src/factory_motion/station.mbt`. The R01
shell is centered 19.5 mm left of the board to align the holes. The deck check
compares XY installation footprints and edge distances. Moving checks use
aligned boxes for the board and MoonPhys sphere covers against boxes for the
cup, links, wrist, quill and a T1 torso proxy. Seats are intended contacts.
The board model ignores residual tilt. No continuous collision, self-collision,
cable sweep, hand contact, dynamics, base balance or tolerance stack is qualified.

## Comparison assumptions

| Platform | Transfer proxy | Speed cap | Dwell |
| --- | --- | ---: | ---: |
| `manual` | 730 mm reach from [0, 240, 1200] mm, 3 kg scenario | 0.55 m/s | 3.6 s |
| `dedicated` | Cartesian head with XYZ stroke bounds [100,550], [60,390], [790,935] mm, 2 kg scenario | 0.80 m/s | 0.9 s |
| `fixed-arm` | Planar SCARA with two 250 mm links, vertical quill and yaw, 1.5 kg or 18 N·m base moment | 0.60 m/s | 1.1 s |
| `t1` | Left seven-joint chain and fixed torso, 1.30 static load factor | 0.30 m/s | 1.6 s |

Timing uses the maximum sampled TCP or joint slope per leg, multiplied by
1.875 for a rest-to-rest quintic, doubled for return, plus dwell. Angular
rate assumptions in radians per second are [2.2, 2.2, 2.8] for the SCARA
and [1.2, 1.2, 1.5, 1.5, 1.8, 1.8, 1.8] for T1. Rates, capacities of the
three baselines and all dwell times need measurement. The SCARA tries both
elbows. T1 uses 28 deterministic initial seeds with damped least squares,
joint clamping and continuation from the prior sample. The accepted errors
are at most 0.25 mm and 0.15°. Jumps above 15° per sample fail. The fastest
valid T1 path wins, with greater angular reserve breaking ties. A failed
search leaves reachability unresolved.

T1's joint order is shoulder pitch, roll, yaw, elbow pitch, forearm rotation,
wrist pitch and wrist yaw. Gravity is 9.80665 m/s². MoonPhys computes moments
from point loads, drive masses at pivots and structure groups at approximate
link midpoints. Both loaded and empty moments count. The partial arm mass
model is about 5.87 kg. Candidate continuous ratings are [24, 24, 8, 24, 8,
8, 8] N·m. The screen freezes the following sources so it can run without
CAD, a private archive or a live device.

- MoonLink `data/r04/{drive-selection.json,bom.csv}` and MoonMold
  `evidence/native-cad/t1-r04/exports/assembly.json` supply drive ratings,
  masses and nominal left pivots. The shoulder pitch pivot is [0,235,1280] mm.
  The T1 body and drive allocations remain provisional.
- MoonLink `data/r02/design.json` supplies the serial [0,−54,−110] mm
  wrist offset and ±65° limits for the R04-derived study. The tool proxy
  [65,0,−178] mm includes an assumed 90 mm extension.
- The counterfactual 66 mm wrist uses [0,0,−66] mm and [0,0,−120] mm
  offsets with ±95° and ±85° wrist limits from the earlier upper-body work.
  Both candidates share the newer shoulder and masses. Upstream limits and
  the static factor come from MoonLink `cad/t1-upper-body/parameters.json`.

## What the first experiment found

At 1 kg on the bare T2 job, standard transfer times in seconds are 5.61
manual, 2.28 dedicated, 2.94 fixed-arm and 5.29 for both T1 wrists. The
standard T2 tray shift overlaps the inspection plate by **12 mm** on every
platform. The near layout clears that interference. The smaller R01 tray also
clears the standard shift. Tests cover all 40 combinations of product, layout,
platform/wrist and disturbance.

| T1 configuration | Time (s) | Peak (N·m) | Angular reserve (°) |
| --- | ---: | ---: | ---: |
| Standard 110 | 5.29 | 14.57 | 0.00 |
| Standard 66 | 5.29 | 16.03 | 12.84 |
| Near 110 | 5.69 | 12.78 | 0.00 |
| Near 66 | 5.38 | 13.98 | 17.29 |
| Near 66, shifted | 5.04 | 13.92 | 16.02 |

The 66 mm design trades extra peak moment for angular reserve. The shifted
standard R01 job still hits the shoulder yaw limit with that wrist. Every
zero-reserve path needs a fresh design review before any physical experiment.

The independent `side_grasp_study` reconstructs the archived Wrist65 R03
left-arm waypoints from `side-grasp-r03.json` and `t1-wrist65-r03.urdf`.
Its 1,100 mm shoulder gives a final tool centre [399.50,150.19,800.54] mm.
Of 1,601 interpolated samples, 634 exceed ±65° pitch and none exceed ±95°.
Reusing the final angles on the two newer shoulder models misses the target
by 298.56 mm (110) or 211.00 mm (66). A fresh 1 kg, 60° side approach at
800 mm height found no complete 33-sample path with either wrist. This
free-space search omits cable and collision checks. Replan the shoulder
pose and wrist interface together before attempting another cable study.
