# DCV2 v0.5.0 — experimental test build

This release focuses on making the camera motion feel less mechanical, especially after a high-G pull.

### What's new

- Spring-based head movement with a little inertial overshoot.
- Faster acceleration-load filtering on release, plus a more controlled spring return.
- New **Head movement strength** slider.
- Less repetitive camera shake using filtered random motion instead of obvious looping sine waves.
- Lower default shake strength (0.22).
- More pronounced dynamic FOV by default (2.6 deg/G), with a wider adjustment range.
- Separate FOV attack and return response.

### Please test

This build changes the core motion model. Please test it in your usual aircraft and report whether the camera returns cleanly after a strong pull, whether the movement is too weak/strong, and whether the shake feels natural.

**Known limitation:** FOV still responds to longitudinal acceleration only; vertical G does not independently drive FOV.

The 0.4.0 add-on module was previously reported working in an initial F-16 test. Version 0.5.0 has not yet been verified in a live FlightGear session.
