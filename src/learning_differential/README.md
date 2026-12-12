# Native differential contracts

Run `moon test --target native src/learning_differential` for the MoonBit
contract and fixture tests. `moon run cmd/reference_differential --target
native -- list` prints the protocol inventory. Use `verify-capture FIXTURE
SOURCE_ROOT MANIFEST_SHA CAPTURE OUTPUT_JSON` to verify an existing capture
against its original manifest and source bytes.

The external oracle, runtime capture generator and upstream training probes
have been retired. Fixture checks establish integrity and local consistency.
They cannot certify numerical equivalence to a fresh upstream run.
