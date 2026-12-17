[README.md](https://github.com/user-attachments/files/36523006/README.md)
# DCV2 — Dynamic Cockpit View 2 for FlightGear

**Version:** 0.6.0 · **Status:** experimental test build · **Target:** FlightGear 2024.1.x

DCV2 is a standalone FlightGear add-on that adds acceleration-driven cockpit-view movement, dynamic field of view (FOV), and camera vibration. It is designed to make the virtual pilot's view feel as though it has mass and inertia instead of behaving like a rigid camera.

> DCV2 is an independent community project and is not affiliated with or endorsed by the FlightGear project.

## Features

- **Spring-based head movement:** the view lags under acceleration, with a small amount of inertial overshoot and a controlled return as G-load is released.
- **Dynamic FOV:** FOV widens under positive longitudinal acceleration and narrows under braking. The effect eases back towards the user's base FOV.
- **In-flight camera shake:** a subtle, filtered vibration layer driven by rapid changes in the aircraft acceleration inputs. It is suppressed while FlightGear reports an active ground-shake signal.
- **Ground camera shake:** a separate, filtered vibration layer driven by FlightGear's ground-shake signal. It can operate even when the aircraft's acceleration inputs are unavailable.
- **Independent shake settings:** in-flight and ground shake each have their own enable switch and intensity slider.
- **Optional settings persistence:** users can choose whether DCV2 should remember settings between FlightGear sessions.
- **Reset to defaults:** restore all DCV2 effect settings from the settings dialog. The **Remember settings** preference is preserved.
- **Native add-on installation:** no edits to FlightGear's core data files are required.

<img width="897" height="1600" alt="WhatsApp Image 2026-12-17 at 19 54 26" src="https://github.com/user-attachments/assets/3f76e761-803a-4322-bdf7-f0fbdc3afb71" />


**F-16 acceleration and braking demo:**  
https://github.com/user-attachments/assets/de595c7a-1a0c-414c-a093-569d78d3385e

**SAAB 35 Draken taxiing demo:**  
https://github.com/user-attachments/assets/e1519541-34e9-4f41-93c9-92fa2489ec8c

## Installation

1. Close FlightGear.
2. Download the release ZIP from the project's [Releases page](https://github.com/Dan263737/DCV2-FlightGear/releases) and extract it.
3. Keep the `DCV2_Addon` folder intact. It must directly contain `addon-config.xml` and `addon-main.nas`.
4. Open FlightGear Launcher and select **Add-ons**.
5. Under **Add-on Module folders**, click **+** and select the extracted `DCV2_Addon` folder (not its parent folder).
6. Start FlightGear.
7. In the simulator menu bar, open **DCV2 → DCV2 Settings**. The **Enable / Disable DCV2** item is also available for quick toggling.

You can also load the folder with FlightGear's `--addon=/path/to/DCV2_Addon` command-line option if you are not using the Launcher. See the [FlightGear add-on documentation](https://wiki.flightgear.org/Addon) for more information.

**Important:** use the release ZIP for installation. The source ZIP is intended for contributors and repository maintenance.

## Updating from an earlier version

1. Close FlightGear.
2. Remove or disable the older DCV2 add-on module folder in the Launcher.
3. Add the new `DCV2_Addon` folder from the 0.6.0 release ZIP.
4. Do not run two copies of DCV2 at the same time.
5. Start FlightGear and open **DCV2 → DCV2 Settings**.

## Settings

| Setting | Range | Default | Description |
|---|---:|---:|---|
| Enable DCV2 camera motion | on/off | on | Master switch for DCV2 effects |
| Head movement strength | 0.00–1.60 | 1.15 | Scales acceleration-driven position changes |
| Enable dynamic FOV | on/off | on | Enables or disables the dynamic FOV effect |
| FOV intensity | 0.00–8.00 deg/G | 2.60 | FOV response to longitudinal acceleration |
| Enable in-flight shake | on/off | on | Enables shake from rapid acceleration changes |
| In-flight shake intensity | 0.00–1.00 | 0.22 | Strength of the in-flight shake layer |
| Enable ground shake | on/off | on | Enables shake from FlightGear's ground-shake signal |
| Ground shake intensity | 0.00–1.00 | 0.22 | Strength of the ground-shake layer |
| Remember settings | on/off | on | Saves DCV2 preferences between sessions |

Settings apply while the simulator is running. When **Remember settings between sessions** is disabled, DCV2 returns to its documented defaults on the next FlightGear launch. The Remember settings preference itself is retained, so the choice to keep it disabled survives the restart.

Use **Reset to defaults** in the DCV2 Settings dialog to restore all effect controls immediately. This does not change whether settings are remembered between sessions.

## Diagnostics

Open **Debug → Browse Internal Properties** and inspect:

- `/sim/dcv2/version`
- `/sim/dcv2/active`
- `/sim/dcv2/input-valid`
- `/sim/dcv2/motion-offset-x-m`
- `/sim/dcv2/motion-offset-y-m`
- `/sim/dcv2/motion-offset-z-m`
- `/sim/dcv2/shake-level`
- `/sim/dcv2/shake-air-level`
- `/sim/dcv2/shake-ground-level`
- `/sim/dcv2/fov-effect-deg`
- `/sim/dcv2/fov-active`

The main acceleration inputs are read from:

- `/accelerations/pilot/x-accel-fps_sec`
- `/accelerations/pilot/y-accel-fps_sec`
- `/accelerations/pilot/z-accel-fps_sec`

Ground shake is read from:

- `/sim/rendering/headshake/groundshake/result-g`

Different aircraft and FDMs can expose different acceleration behaviour and axis conventions. If `input-valid` is `0`, the expected acceleration properties are not available to DCV2, so acceleration-driven head movement, FOV, and in-flight shake cannot operate normally. Ground shake can still work independently when its FlightGear property is available. It still requires DCV2 to be enabled and an internal cockpit view to be active.

The `/sim/dcv2/active` property indicates whether the acceleration-driven DCV2 view is active; it does not by itself indicate whether ground shake is working. Use `/sim/dcv2/shake-ground-level` to inspect the ground-shake contribution.

When reporting a problem, please include:

- FlightGear version and operating system
- Aircraft name and FDM, if known
- Whether the view is internal or external
- Values of `active`, `input-valid`, `shake-level`, `shake-air-level`, `shake-ground-level`, and `fov-effect-deg`
- A short description of the manoeuvre and what the camera did

## Known limitations

- In-flight shake is driven by rapid acceleration changes, not by a dedicated turbulence model.
- In-flight shake requires the acceleration properties used by DCV2 to be available from the active aircraft/FDM.
- Ground shake depends on FlightGear or the active aircraft setup providing the ground-shake result property.
- FOV responds to the longitudinal acceleration axis. Vertical G does not independently drive FOV in this version.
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
└── gui/
    └── dialogs/
        └── dcv2-options.xml
```

## Contributing

Bug reports and test feedback are welcome. Before opening an issue, check whether it has already been reported. For code changes, describe the FlightGear version and aircraft/FDM used for testing.
