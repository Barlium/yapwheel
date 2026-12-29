# Testing

Green tests show that the app matches the protocol as described. They do not
show that a real robot behaves that way. See [ROBOT_TEST.md](ROBOT_TEST.md).

## Data that does not come from this code

- Fixed values from [PROTOCOL.md](PROTOCOL.md) are literals in the tests.
- `test/fixtures/*.json` was written by the Python original: all 63 x 63 control
  packets, 200 camera frames, 50 battery runs, 50 cut up status streams and 20
  sound blocks. Never change these files to make a test green.

## Cross-check with the Python original

On 29 December 2026 the original Python classes for control and camera ran
against `tool/fake_robot.dart` (Python 3.15.2, Pillow 13.0.0):

| Check | Result |
|---|---|
| Connect | ok |
| Read status: battery 60, Wi-Fi 5 | ok |
| Drive with 6/-6 for 2 s | ok |
| Disconnect with a neutral packet | ok, last packet 0/0 |
| Decode 20 camera pictures, 640 x 360 | ok |
| Errors counted by the simulator | 0 of 13 packets |

Sound is not part of it: both sides need local port 8081 and cannot share it on
one computer.

## Long run

`dart run tool/soak_test.dart` on 29 December 2026: 2 minutes of cut up packets
and broken pictures over real sockets. 600 status messages and 2400 pictures
arrived, 2826 control packets were sent, memory did not grow, no errors.

## On a device

The integration tests need an emulator or a phone. The microphone has to be
allowed first, because the system question cannot be answered by a test:

```bash
flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
adb shell pm grant app.yapwheel.controller android.permission.RECORD_AUDIO
flutter test integration_test/app_test.dart
flutter drive --profile --driver=test_driver/integration_test.dart \
  --target=integration_test/performance_test.dart
```

Results on 29 December 2026 with an Android 14 emulator (arm64, no window):

| Check | Result |
|---|---|
| Connect, drive in all three modes, stop, talk, photo, sound, lost signal, disconnect | ok |
| Practice mode | ok |
| Release APK starts and drives in practice mode without any network | ok |
| Pictures shown in the profile build | 20 per second, all that the simulator sends |
| Building a frame | 0.3 ms median, 0.9 ms for 90 % |
| Drawing a frame | 15.5 ms median, 22.5 ms for 90 % |

A real phone was not measured. From moving the joystick to the packet at the
simulator it takes less than 50 ms, checked by `control_isolate_test.dart`.
