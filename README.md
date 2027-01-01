# Yapwheel

[Deutsch](README.de.md)

Unofficial remote control app for a one-wheeled RC robot: drive it, see through
its camera and talk through it.

**Works with the real robot.** The maintainer tested the Android version with one
in December 2026. If you own the robot, please go through
[docs/ROBOT_TEST.md](docs/ROBOT_TEST.md) too and tell us what happened, because
other phones may behave differently.

Yapwheel is free. If you like it, you can buy me a coffee:

[![Support me on Ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/mossmonaut)

![Cockpit with joystick, camera picture, stop and talk](docs/screenshots/comic_cockpit_joystick.png)

| Connect | Portrait | Sounds | Settings |
|---|---|---|---|
| ![Start screen](docs/screenshots/comic_start.png) | ![Cockpit in portrait](docs/screenshots/comic_cockpit_portrait.png) | ![Sounds](docs/screenshots/comic_sounds.png) | ![Settings](docs/screenshots/comic_settings.png) |

The same app in the look "Clean", chosen in the settings:

![Cockpit in the clean look](docs/screenshots/cockpit_joystick.png)

| Connect | Portrait | Sounds | Settings |
|---|---|---|---|
| ![Start screen](docs/screenshots/start.png) | ![Cockpit in portrait](docs/screenshots/cockpit_portrait.png) | ![Sounds](docs/screenshots/sounds.png) | ![Settings](docs/screenshots/settings.png) |

## What it can do

- Drive with a joystick, arrows, by tilting the phone or with a keyboard
- Live camera picture, photos into your gallery
- Talk through the robot, play your own recordings and audio
  files (WAV, MP3, M4A and whatever else your phone can decode)
- Speed limit for children, left-handed layout, German and English
- Two looks: Comic (default) and Clean
- Practice mode without a robot
- No account, no advertising, no tracking, see [PRIVACY.md](PRIVACY.md)

## Install

### Android 7 or newer

1. Open the **Releases** page of this repository on your phone and download the
   file that ends with `.apk`.
2. Tap the file. If Android asks, allow your browser to install apps.
3. Tap **Install**, then open **Yapwheel**.

A copy from here and one from Google Play usually have different signatures.
One cannot update the other: uninstall the old one first. That deletes your
settings and sounds.

### iPhone and iPad with iOS 15 or newer

This needs a Mac and your own Apple ID. The free one is enough.

1. Install **Xcode** from the App Store and
   [Flutter](https://docs.flutter.dev/get-started/install).
2. Download this repository and open a terminal in its folder. Run
   `flutter pub get`, then `open ios/Runner.xcworkspace`.
3. In Xcode choose **Runner**, then **Signing & Capabilities**, and pick your
   Apple ID as the team. If Xcode says the identifier is taken, change it, for
   example by adding your name.
4. Connect the iPhone with a cable, allow the computer, and turn on
   **Settings > Privacy & Security > Developer Mode**.
5. Run `flutter run --release`.
6. The first start is blocked. Allow it in **Settings > General > VPN & Device
   Management**.

Apps signed with a free Apple ID stop working **after 7 days**. Repeat step 5
then. Your settings stay.

## Connect the robot

1. Turn on the robot. **1 / Run** drives, so hold it upright. **2 / On** only
   runs the camera.
2. Open the Wi-Fi settings of your phone and choose the network that starts with
   `CL4P-TP`. It has no internet, that is normal. Stay connected if Android asks.
3. Open Yapwheel and tap **Connect**.

Start with speed 1 to 3 and lots of space. **Stop** is always the red button.
No robot at hand? Tap **Try without a robot**.

## Build it yourself

You need Flutter 3.50.4 (stable).

```bash
flutter pub get
flutter test
flutter build apk --release
```

Without your own key the APK is signed with the debug key. That is fine for
trying it out, but not for publishing.

`dart run tool/fake_robot.dart` starts a simulated robot on your computer. In
the Android emulator use the address `10.0.2.2`.

## Take part

Read [CONTRIBUTING.md](CONTRIBUTING.md). More details:
[architecture](docs/ARCHITECTURE.md), [protocol](docs/PROTOCOL.md),
[features and their tests](docs/FEATURES.md), [testing](docs/TESTING.md),
[decisions](docs/DECISIONS.md), [releasing](docs/RELEASE.md).

## Legal

Yapwheel is not a product of Gearbox or 2K and is not connected to them. It
contains no original sounds, graphics or logos. Licensed under the
[MIT licence](LICENSE), see also
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
