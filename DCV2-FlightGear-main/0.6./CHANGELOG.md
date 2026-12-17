# Changelog

## 0.6.0 — experimental test build

- Split camera shake into independently enabled and adjustable in-flight and ground effects.
- In-flight shake responds to rapid acceleration changes and is suppressed while FlightGear reports an active ground-shake signal.
- Ground shake now reads FlightGear's ground-shake result independently of the aircraft acceleration input properties.
- Added separate intensity sliders and enable switches for both shake modes.
- Added **Remember settings between sessions**. When disabled, DCV2 starts with its documented defaults on the next FlightGear launch.
- Added a **Reset to defaults** button to restore all DCV2 effect settings without changing the Remember settings preference.
- Kept the spring-based head movement and dynamic FOV behaviour from 0.5.0.

## 0.5.0 — experimental test build

- Replaced first-order camera-position smoothing with spring-based inertial movement.
- Added a softer, more controlled return when the G-load drops or reverses.
- Increased the available head-motion range slightly and added a `Head movement strength` slider.
- Made acceleration filtering release faster than it builds, to reduce the slow float-back after a high-G pull.
- Replaced repeating sinusoidal shake with filtered random motion driven by acceleration changes and the ground-shake input.
- Reduced the default camera-shake strength to 0.22.
- Increased the default FOV intensity to 2.6 deg/G and expanded the slider range to 8 deg/G.
- Split FOV attack and return response so the onset is more immediate while the return remains smooth.
- Added motion-offset diagnostic properties.

## 0.4.0 - not public

- First native FlightGear Add-on Module package.
- Added the DCV2 menu and settings dialog.
- Added acceleration-driven head translation, camera shake, and dynamic FOV.
