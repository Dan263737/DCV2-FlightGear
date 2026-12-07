# DCV2 — Dynamic Cockpit View 2 for FlightGear

**Version:** 0.5.0 · **Release:** first public release · **Status:** experimental / test build · **Target:** FlightGear 2024.1

DCV2 is a standalone FlightGear add-on that adds acceleration-driven cockpit-view movement, dynamic field of view (FOV), and camera vibration. It is designed to make the virtual pilot's view feel like it has mass and inertia instead of behaving like a rigid camera.

DCV2 v0.5.0 is the first public release. It has been tested in FlightGear 2024.1. The project is experimental, and behaviour may vary depending on the aircraft and its flight dynamics model (FDM).

> DCV2 is an independent community project and is not affiliated with or endorsed by the FlightGear project.

## Features

- **Spring-based head movement:** the view lags under acceleration, with a small amount of inertial overshoot and a controlled return when G-load is released.
- **Dynamic FOV:** FOV widens under positive longitudinal acceleration and narrows under braking. The effect eases back toward the user's base FOV.
- **Camera shake:** smooth, band-limited noise driven by rapid acceleration changes and the available ground-shake signal.
- **In-simulator settings:** enable or disable DCV2 and adjust head movement strength, FOV intensity, and shake strength from the `DCV2` menu.
- **Native add-on installation:** no edits to FlightGear's core data files are required.
<img width="2040" height="1144" alt="pic1" src="https://github.com/user-attachments/assets/0f944927-fffb-4bc1-85c2-fdc24dc34c16" />

Speed up and applying brakes in F16 (BGSF):
https://github.com/user-attachments/assets/de595c7a-1a0c-414c-a093-569d78d3385e



Taxiing in SAAB 35 Draken (BIKF):
https://github.com/user-attachments/assets/e1519541-34e9-4f41-93c9-92fa2489ec8c





## Install

1. Close FlightGear.
2. Download the ZIP from the project's Releases page and extract it.
3. Keep the `DCV2_Addon` folder intact. It must directly contain `addon-config.xml` and `addon-main.nas`.
4. Open FlightGear Launcher and select **Add-ons**.
5. Under **Add-on Module folders**, click **+** and select the extracted `DCV2_Addon` folder (not its parent folder).
6. Start FlightGear.
7. In the simulator menu bar, open **DCV2 → DCV2 Settings**.

You can also load the folder with FlightGear's `--addon=/path/to/DCV2_Addon` command-line option.

## Note for users who installed a development build manually

Do not run two copies of DCV2 at the same time.

1. Close FlightGear.
2. Remove or disable the older DCV2 add-on module folder in the Launcher, then add the new `DCV2_Addon` folder.
3. Move any older `dcv2.nas` or `fgcockpitmotion.nas` file out of `%APPDATA%/flightgear.org/Nasal` so it cannot run alongside this module.
4. If you previously patched `FG_ROOT/gui/dialogs/cockpit-view.xml`, keep your backup. The native add-on does not need that patch; restore the backup only after checking that it is the correct original file.
5. Start FlightGear and check **DCV2 → DCV2 Settings**.

## Settings

| Setting | Range | Default | Description |
|---|---:|---:|---|
| Enable DCV2 camera motion | on/off | on | Master switch for camera motion |
| Head movement strength | 0.00–1.60 | 1.15 | Scales acceleration-driven position changes |
| Enable dynamic FOV | on/off | on | Separate FOV switch |
| FOV intensity | 0.00–8.00 deg/G | 2.60 | FOV response to longitudinal acceleration |
| Camera shake strength | 0.00–1.00 | 0.22 | Scales the vibration layer |

Settings apply while the simulator is running. To disable only the FOV effect, leave DCV2 enabled and switch off **Enable dynamic FOV**.

## Diagnostics

Open **Debug → Browse Internal Properties** and inspect:

- `/sim/dcv2/version`
- `/sim/dcv2/active`
- `/sim/dcv2/input-valid`
- `/sim/dcv2/motion-offset-x-m`
- `/sim/dcv2/motion-offset-y-m`
- `/sim/dcv2/motion-offset-z-m`
- `/sim/dcv2/shake-level`
- `/sim/dcv2/fov-effect-deg`
- `/sim/dcv2/fov-active`

The main acceleration inputs are read from:

- `/accelerations/pilot/x-accel-fps_sec`
- `/accelerations/pilot/y-accel-fps_sec`
- `/accelerations/pilot/z-accel-fps_sec`

Different aircraft and FDMs can expose different acceleration behaviour and axis conventions. If `input-valid` is `0`, the expected acceleration properties are not available to DCV2.

When reporting a problem, please include:

- FlightGear version and operating system
- Aircraft name and FDM, if known
- Whether the view is internal or external
- Values of `active`, `input-valid`, `shake-level`, and `fov-effect-deg`
- A short description of the manoeuvre and what the camera did

## Known limitations

- FOV currently responds to the longitudinal acceleration axis. Vertical G does not independently drive FOV in this version.
- Motion depends on acceleration properties exposed by the aircraft/FDM. Axis signs and magnitudes may vary.
- The motion is a visual effect, not a medical or engineering simulation of a pilot's actual head/neck biomechanics.
- This project is experimental. Back up your settings and remove the add-on if it causes unexpected behaviour.

## Project structure

```text
DCV2_Addon/
├── addon-config.xml
├── addon-main.nas
├── addon-metadata.xml
├── addon-menubar-items.xml
├── gui/
│   └── dialogs/
│       └── dcv2-options.xml
├── README.md
└── CHANGELOG.md
```

## Contributing

Bug reports and test feedback are welcome. Before opening an issue, check whether it has already been reported. For code changes, describe the FlightGear version and aircraft/FDM used for testing.
