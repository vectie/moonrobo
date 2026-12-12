# MoonRobo cockpit

<!-- impeccable:product-schema 1 -->

## Platform

web

The browser and the packaged desktop app share the MoonBit Rabbita cockpit.
Design for a laptop or desktop first, with a compact phone layout.

## Users

The primary user is an operator returning to the selected robot. Their first
job is to recover the context of the work and identify the next safe step.
They may also inspect a model, test a console offline, review an incident
or compare experiment results.

## Product purpose

Help the operator answer three questions. Which robot am I looking at?
What happened on the previous attempt? What can I do with the evidence
available now?

## Operating context

One cockpit serves sample, recorded and live work. A simulated target may
differ from the robot selected in the RoboBook. The operator can return
after a disconnect, a change of shift or another task.

## Capabilities and constraints

The [product contract](docs/PRODUCT_CONTRACT.md) governs execution and
ownership. The [operator workflow](docs/OPERATOR_WORKFLOW.md) describes
shipped behavior. Opening saved work is an inspection. It cannot grant
authority or replay a command. A missing result may warrant stopping.

Use the shared MoonVis controls and icons. Keep keyboard navigation and
visible focus. Localize system text and preserve user content, paths and
identifiers. Pair every consequential status with words.

## Evidence on hand

The [cockpit checks](docs/qualification/COCKPIT_RETURN_20261213.md) cover
returning to an interrupted task, a saved comparison and a recorded trial.
The [earlier checks](docs/qualification/MOONROBO_AFTER_REFACTOR_20261212.md#follow-up-verification)
cover the underlying execution, workload and replay evidence.
Physical results require independent evidence for the named device.
