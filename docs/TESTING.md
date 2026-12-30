# Testing

Green tests show that the app matches the protocol as described. They do not
show that a real robot behaves that way. See [ROBOT_TEST.md](ROBOT_TEST.md).

## Data that does not come from this code

- Fixed values from [PROTOCOL.md](PROTOCOL.md) are literals in the tests.
- `test/fixtures/*.json` was written by the Python original: all 63 x 63 control
  packets, 200 camera frames, 50 battery runs, 50 cut up status streams and 20
  sound blocks. Never change these files to make a test green.

## Two looks

All safety tests of the cockpit, the golden images, the checks at 200 % text size
and the guidelines for contrast, labels and touch size run in both looks.
`look_test.dart` changes the look while driving: no axis changes and the
connection stays.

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
flutter test integration_test/decoder_test.dart
flutter drive --profile --driver=test_driver/integration_test.dart \
  --target=integration_test/performance_test.dart
```

Results on 29 December 2026 with an Android 14 emulator (arm64, no window):

| Check | Result |
|---|---|
| Connect, drive in all three modes, stop, talk, photo, sound, lost signal, disconnect | ok |
| Practice mode | ok |
| Release APK starts and drives in practice mode without any network | ok |

The profile build in both looks on the same emulator, 30 December 2026:

| Measured | Clean | Comic |
|---|---|---|
| Pictures shown, the simulator sends 20 per second | 19.9 | 20.1 |
| Building a frame, median / 90 % | 0.2 / 0.4 ms | 0.3 / 0.7 ms |
| Drawing a frame, median / 90 % | 14.5 / 17.7 ms | 16.4 / 18.7 ms |

`decoder_test.dart` feeds small files into the real decoders of the phone. All
8 tests passed on the Android 14 emulator and the iOS 17 simulator, 30 December
2026.

The long test in `app_test.dart` needs a running microphone in the emulator. Do
not start it with `-no-audio`. `flutter test` removes the app at the end, so the
microphone has to be allowed again before every run. Shortly after starting the
emulator the test still timed out three times while waiting for sound (twice for
the voice, once for a recording). After that it passed every time it was loaded.

A real phone was not measured. From moving the joystick to the packet at the
simulator it takes less than 50 ms, checked by `control_isolate_test.dart`.

## On iOS

On 29 December 2026, iPhone 16 simulator with iOS 18.6: the practice mode test
in `integration_test/app_test.dart` passes. The full flow with talking **did not
finish**: macOS first asks whether the simulator may use the microphone of the
Mac, and without an answer the audio system of the simulator ends the app. Allow
it under System Settings > Privacy & Security > Microphone and run it again. The
release build without signing works. Not tried on a real iPhone.

## Do the tests notice mistakes?

On 29 December 2026 each of these mistakes was put into a copy of the project,
one at a time, and all 436 tests ran:

| Mistake | Failed tests | For example |
|---|---|---|
| Throttle and steering swapped | 67 | packet for throttle 31, steering 0 |
| Negative axis as two's complement | 9 | packet for throttle -31, steering 0 |
| One wrong index in the checksum | 1 | checksum with every field filled |
| Status limit 3 s instead of 2 s | 18 | protocol numbers and time limits stay as specified |
| Drives on by itself after a lock | 3 | SAFE-4 after a lock only a new gesture drives |
| `inactive` does not stop | 12 | SAFE-6 joystick: inactive stops |
| No neutral packet when disconnecting | 6 | disconnecting while connecting closes the late socket |
| Picture correction off by one byte | 24 | F-11 delivers restored pictures from the robot |
| Resampling without low-pass | 2 | 44100 Hz: 8 kHz is at least 30 dB quieter |
| Stop does not end talking | 8 | joystick: SAFE-7 Stop also ends talking |

None went unnoticed.
