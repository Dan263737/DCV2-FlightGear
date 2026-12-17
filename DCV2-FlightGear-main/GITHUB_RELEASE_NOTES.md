# DCV2 v0.6.0 — experimental test build

DCV2 0.6.0 keeps the spring-based cockpit movement and dynamic FOV from 0.5.0, while making camera shake easier to tune for different phases of operation.

## What's new

- Separate **in-flight camera shake** and **ground camera shake** controls.
- Independent enable switches and intensity sliders for each shake mode.
- In-flight shake is driven by rapid changes in the aircraft acceleration inputs.
- Ground shake is driven by FlightGear's ground-shake result property and can operate even when the aircraft's acceleration input properties are unavailable.
- Optional **Remember settings between sessions** preference.
- A **Reset to defaults** button restores all DCV2 effect settings while preserving the Remember settings preference.
- The custom settings dialog is included in the repository source tree as well as the release package.

## Installation

1. Close FlightGear.
2. Download `DCV2-FlightGear-v0.6.0-release.zip` from this GitHub release and extract it.
3. Keep the `DCV2_Addon` folder intact. It must directly contain `addon-config.xml` and `addon-main.nas`.
4. In FlightGear Launcher, open **Add-ons** and add the extracted `DCV2_Addon` folder under **Add-on Module folders**.
5. Start FlightGear and open **DCV2 → DCV2 Settings** from the in-simulator menu bar.

No edits to `FG_ROOT` are required. Do not install the source ZIP as the add-on; use the release ZIP.

## Please test

Please test the add-on in your usual aircraft, especially:

- Opening **DCV2 → DCV2 Settings**.
- Turning in-flight shake off while leaving ground shake on, and vice versa.
- Taxiing, takeoff, flight, landing and rollout.
- Toggling **Remember settings between sessions**, changing some values, and restarting FlightGear.
- Using **Reset to defaults** and checking that all effect controls return to their documented default values.
- Switching between internal and external views.

Please include your FlightGear version, aircraft, and any relevant console error in bug reports.

## Known limitations

- In-flight shake depends on the acceleration properties exposed by the aircraft/FDM.
- Ground shake depends on FlightGear's `/sim/rendering/headshake/groundshake/result-g` property being provided by the active setup.
- Different aircraft and FDMs can expose different acceleration behaviour and axis conventions.
- This is an experimental visual effect, not a physical simulation of pilot biomechanics.
