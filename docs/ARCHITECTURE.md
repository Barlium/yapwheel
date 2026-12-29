# Architecture

```
lib/
  core/       pure Dart, no Flutter: protocol, control, camera, audio, input, simulator
    ports/    interfaces to everything outside: time, network, sensors, storage
  platform/   thin real versions of the ports, no decisions
    io/       the ones without Flutter, usable inside isolates
  config/     the only place that reads build-time values
  data/       settings and sounds with validation
  session/    connects core to the screens with ChangeNotifier and ValueNotifier
  features/   screens, one folder each, never importing each other
  ui/         the two looks (`look.dart`), shared widgets, comic painters in `ink/`
  l10n/       German and English texts
```

`test/architecture/imports_test.dart` checks the borders.

## Isolates

| Isolate | Does | Logic | Shell |
|---|---|---|---|
| main | screens, decoding pictures, sound | | |
| control | TCP socket, send rhythm, time limits | `ControlEngine` | `ControlIsolate` |
| camera | HTTP, cutting and restoring frames | `CameraEngine` | `CameraIsolate` |

The logic never knows that it runs in an isolate. That is why the safety rules
can be tested with fake time.

The screens send a heartbeat with the wanted axes every 40 ms. If they hang, the
control isolate still notices and stops the robot. Do not remove this isolate.

## Safety rules

The robot is a real machine. These rules come before comfort and design. Tests
carry their IDs.

| ID | Rule |
|---|---|
| SAFE-1 | After connecting, driving is locked until a valid status arrives. |
| SAFE-2 | Without a status for 2.0 s the axes go to 0/0 and driving is locked. |
| SAFE-3 | Without a heartbeat from the screens for 0.75 s the same happens. |
| SAFE-4 | After a lock the robot never drives on by itself. The finger has to go up and down again. |
| SAFE-5 | Release, pointer cancel, leaving the cockpit, changing the mode and rotating the device set the axes to 0/0 at once. |
| SAFE-6 | Every app state except `resumed` stops driving, talking and sounds. |
| SAFE-7 | Stop works at once, also ends talking and sounds, is visible on every cockpit screen and always usable. |
| SAFE-8 | A neutral packet is sent before the TCP socket closes, if possible. |
| SAFE-9 | Talking and sounds only run while the status is fresh. |
| SAFE-10 | Axes are always within -31 to 31. Other values throw an `ArgumentError`. |

How SAFE-4 works: every finger or key that goes down gets a higher gesture
number. A lock blocks all numbers seen so far. `DriveInput` also forgets all
fingers when driving is locked, so there are two independent barriers.

## Connection

```
disconnected → connecting → waitingForStatus → ready ⇄ locked
                         ↘ failed(reason)
```

`ControlSession` leads through it. A broken connection is tried again exactly
once after 1 s. On iOS the very first attempt is repeated for 15 s, because the
system's local network prompt makes it fail.
