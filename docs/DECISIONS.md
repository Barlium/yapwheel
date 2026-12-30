# Decisions

Choices that are not obvious from the code, newest last.

| # | Decision | Why |
|---|---|---|
| 1 | No Material or Cupertino. All widgets sit on `package:flutter/widgets.dart`. | Both libraries are leaving the Flutter core. The design has its own look anyway. |
| 2 | `targetSdk 36`, not 37. | Google Play requires at least 36. From 37 on `ACCESS_LOCAL_NETWORK` is a mandatory runtime permission, below it must not be requested. Raising the value means adding that permission to `PermissionGate`. |
| 3 | Hand-written fakes only, no `mocktail`. | Every interface is small enough. Fakes record calls, so one package less. |
| 4 | Real sockets and timers live in `lib/platform/io/`, the interfaces in `lib/core/ports/`. The simulator is the only file in `lib/core` that opens sockets itself. | `lib/core` stays replaceable piece by piece, and isolates can create the real versions because these files do not import Flutter. |
| 5 | The practice room is 32 drawn JPEGs that turn with the steering. | The robot sends JPEG and Flutter cannot encode it. Ready-made files also work on the command line. |
| 6 | Time limits lock at exactly 2.0 s and 0.75 s, not only after them. | The original treats a status as fresh only below 2 s but locks above 2 s. The stricter reading is the safe one. |
| 7 | Keys and arrows form one set of directions, the joystick is added and limited to full strength. | Matches the original for keys plus buttons and never exceeds the chosen speed. |
| 8 | An extra layer `lib/session/` between `core` and `features`. | Several screens share one connection, but features must not import each other. |
| 9 | Stop works on touch down, not on release. | It is faster and also works when the finger slips. |
| 10 | The camera stream is closed while the app is hidden and opens again in the foreground. | Saves battery. Control stays connected and neutral. |
| 11 | A back gesture in the cockpit stops the robot but does not disconnect. | The joystick sits near the edge where Android starts this gesture. |
| 12 | On iOS the app connects automatically only after a first manual connection. | The first attempt makes iOS ask for the local network. That question should not come out of nowhere. |
| 13 | The help about the local network permission is only shown on iPhones, unless the system reports exactly this reason. | Android with target SDK 36 has no such permission. |
| 14 | Own channel `yapwheel/device` for the microphone permission and the screen rotation. | No plugin in use can tell "denied" from "blocked", and tilt control needs the rotation. |
| 15 | Phones in other languages get English. | More people understand it. |
| 16 | The file picker offers all files, not only WAV. | Many Android file managers do not know the type and would grey the files out. The importer checks the content. |
| 17 | `WRITE_EXTERNAL_STORAGE` up to Android 10. | Without it a photo cannot be saved there. Newer versions need no permission. |
| 18 | Renaming and deleting sit behind a pencil in each row. | The design shows no place for them, but both are required. |
| 19 | A sound keeps playing when its screen is closed. | Driving while a sound plays is wanted. Stop, losing the signal and leaving the app end it. |
| 20 | Texts use named parameters. | Two numbers in one text were once swapped without any error. Named ones cannot be. |
| 21 | Android backups are off. | Settings and sounds stay on the device, as the privacy text says. |
| 22 | The practice robot forgets old packets. | The simulator keeps everything for tests, which would grow without end in the app. |
| 23 | The report is always English. | It is read by developers. |
| 24 | The voice is sent every 58 ms, with at most four packets waiting. | On an Android emulator the microphone gave 700 ms of sound within 200 ms. Sending that at once does not match the protocol. |
| 25 | One `AppLook` object decides all colours, text styles and shapes. Features only say what they show and never ask which look is active. | Two looks with `if` in every screen would drift apart, and a third would be impossible. |
| 26 | Everything to touch has the same place and size in both looks. | Fingers remember where Stop is. Shadows, tilted texts and the star behind Talk are only paint. |
| 27 | All comic shapes are painted by code with fixed seeds, no pictures. | Sharp on every screen, the same in every test, and clearly our own work. |
| 28 | A single edge of ink around light letters is made of four shadows without blur. | A real outline needs every text twice, which screen readers and tests would see. |
| 29 | Headlines grow to at most 1.5 times with the system text size. | They are large already. At 200 % single words did not fit into a line. |
| 30 | The comic look is the default, also after an update and for unknown stored values. Without a `LookScope` single widgets still use the clear one. | Wish of the owner. Only a look chosen by hand is stored, so everyone who never chose gets the new one. |
| 31 | Other audio formats go through the decoders of Android and iOS, not through a package. | FFmpeg packages are large and bring licences of their own. The price: which formats work depends on the phone. MP3, M4A and FLAC work on both. |
