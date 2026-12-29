# Protocol

What the app knows about the robot. Everything comes from an MIT-licensed
Python program (see [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md)), not
from official documentation. Unknown bytes are shown in Diagnostics and never
guessed.

The robot opens its own Wi-Fi without internet. There is no login and no
encryption.

| Channel | Protocol | Port |
|---|---|---|
| Control and status | TCP | 2000 |
| Camera | HTTP `GET /` | 8080 |
| Sound to the robot | UDP, source and destination port | 8081 |

All numbers and time limits live in
`lib/core/protocol/protocol_constants.dart`.

## Control packet, app to robot, 22 bytes

| Byte | Value |
|---|---|
| 0 | `0xAA` |
| 1 | `0x01` |
| 7 | steering, positive is right |
| 9 | throttle, positive is forwards |
| 20 | checksum |
| 21 | `0xBB` |
| others | `0x00` |

An axis is sign plus magnitude from -31 to 31: `v >= 0 ? v : 0x80 | -v`.

Checksum: start with `0x7C`, add bytes 1, 2, 4, 7, 11, 16, subtract bytes 3, 5,
6, 8, 9, 10, 12, 13, 14, 15, 17, 18, 19, invert, keep the low byte.

| Throttle | Steering | Packet |
|---|---|---|
| 0 | 0 | `aa0100000000000000000000000000000000000082bb` |
| 31 | 0 | `aa01000000000000001f00000000000000000000a1bb` |
| 0 | -31 | `aa0100000000009f000000000000000000000000e3bb` |
| -12 | 20 | `aa01000000000014008c00000000000000000000fabb` |

A packet goes out at least every 150 ms. Changed axes go out at most every
40 ms, but a change to 0/0 never waits.

## Status, robot to app, 22 bytes

Byte 0 is `0xEE`, byte 21 is `0xDD`, byte 2 the battery (0 to 100), byte 3 the
Wi-Fi strength (0 to 6). TCP may split and join messages. If byte 21 is wrong,
exactly one byte is dropped before looking again.

The battery reading jumps. The display uses the median of the last nine valid
values, smoothed with factor 0.12, in steps of five. Three invalid values in a
row show as unknown.

## Camera

`GET /` on port 8080 returns an endless stream of JPEG frames with headers in
between. A frame starts at `FF D8`. Its size is the last `Content-Length` before
that, or it ends at `FF D9`. The limit is 2 MiB.

The robot alters each frame. With `N` as the size of the block, this only
applies if `N >= 263` and the big-endian number in bytes `N-6 … N-3` is `N-4`:

1. Bytes `N-2` and `N-1` move to `N-6` and `N-5`, byte `N-4` becomes 0.
2. The byte at `(N-4) / 2 + (byte[N-149] + byte[N-263]) % 10` is inverted.
3. The image is the first `N-4` bytes.

## Sound

Raw PCM, 16 bit signed little endian, mono, 11,025 Hz. Each UDP packet holds
640 samples (1280 bytes, 58.05 ms) without a header.
