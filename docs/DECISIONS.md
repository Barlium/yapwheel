# Decisions

Choices that are not obvious from the code, newest last.

| # | Decision | Why |
|---|---|---|
| 1 | No Material or Cupertino. All widgets sit on `package:flutter/widgets.dart`. | Both libraries are leaving the Flutter core. The design has its own look anyway. |
| 2 | `targetSdk 36`, not 37. | Google Play requires at least 36. From 37 on `ACCESS_LOCAL_NETWORK` is a mandatory runtime permission, below it must not be requested. Raising the value means adding that permission to `PermissionGate`. |
| 3 | Hand-written fakes only, no `mocktail`. | Every interface is small enough. Fakes record calls, so one package less. |
| 4 | Real sockets and timers live in `lib/platform/io/`, the interfaces in `lib/core/ports/`. The simulator is the only file in `lib/core` that opens sockets itself. | `lib/core` stays replaceable piece by piece, and isolates can create the real versions because these files do not import Flutter. |
| 5 | The practice room is 32 drawn JPEGs that turn with the steering. | The robot sends JPEG and Flutter cannot encode it. Ready-made files also work on the command line. |
