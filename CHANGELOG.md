# Changelog

All notable changes. Versions follow [SemVer](https://semver.org).

## [Unreleased]

### Added

- Import of MP3, M4A, FLAC and other audio files, not only WAV. A bar shows the
  progress, and the import can be cancelled.
- New look "Comic" with ink lines, hard shadows and dots. It is the default. The
  look "Clean" from before can be chosen at the top of the settings, which works
  at once and also while driving.

### Changed

- The look "Clean" uses the fonts Gabarito and Figtree instead of Barlow.
- Very large system texts no longer break words in the middle on phones from
  390 dp wide.

## [1.0.0] - 2026-12-29

Not yet tested on a real robot.

### Added

- Project setup with German and English texts, own design tokens and CI.
- Robot protocol: control packets, status parser, camera frames, battery
  smoothing, checked against data from the Python original.
- Robot simulator with real sockets and `tool/fake_robot.dart`.
- Control in its own isolate with all safety rules, input for joystick, arrows,
  tilt and keyboard.
- Live camera picture that reconnects by itself.
- Cockpit in landscape and portrait with joystick, arrows, tilt and keyboard.
- Settings that survive wrong stored values.
- Guided connecting with real progress and help that fits the problem.
- Android keeps the traffic on the robot's Wi-Fi although it has no internet.
- Talking through the robot, own sounds from recordings and WAV files, photos.
- Settings, privacy and licences, diagnostics with a report, practice mode without a robot.
- Own app icon and launch screen, transparent system bars on Android.
- The voice is sent in a steady rhythm, even when the phone records in bursts.
- Scripts for the signing key and the release, guides for installing and releasing.
