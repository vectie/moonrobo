# MoonPhys contact queries

Run `moon run --target native cmd/reference_apic_export -- collide-native request.json`.
The request supplies `source_mjcf`, `qpos`, `contact_capacity` and `output`.
Use a fresh directory and a finite position vector in model order with a unit
root quaternion. Velocities start at zero. The command runs forward kinematics
and contact detection without advancing the clock. It writes the original pose,
world-space contacts and a receipt bound to the loaded geometry.

Contact normals point from the first named body to the second. The query
fails if the capacity is exceeded. Binary model and adapter requests cannot
be used. `sources.json` records the original offline comparison materials.
