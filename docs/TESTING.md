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
