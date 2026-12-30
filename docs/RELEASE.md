# Releasing

Rules of Google checked on 29 December 2026. Look at the linked pages again
before you publish.

## Before the first push

Name and email address in the commits become public. To hide the address, turn
on "Keep my email addresses private" on GitHub and use the noreply address shown
there (`ID+NAME@users.noreply.github.com`):

```bash
git config user.email "ID+NAME@users.noreply.github.com"
```

This only changes new commits. Old ones keep their address unless the history is
rewritten, which is only harmless before the first push. Then:

```bash
tool/check_repo.sh
git push -u origin main
```

## Once: key and link

1. `tool/make_keystore.sh` asks for a password, creates the upload key **outside
   of the repository** and writes `android/key.properties`. Keep a copy of the
   key and the password in a safe place. Both are never checked in.
2. Copy `config/app_links.example.json` to `config/app_links.json` and enter the
   address of the repository. It is only for this link. Never put passwords or
   keys in there, everybody can read it out of the finished app.

3. In Android Studio open **SDK Manager > SDK Tools** and install **Android SDK
   Command-line Tools**. Without them Flutter builds the app bundle but reports
   "failed to strip debug symbols".

## Every version

1. Raise `version` in `pubspec.yaml` (`1.0.1+2`: name, then a number that has to
   grow) and `lib/config/app_version.dart`. A test compares them.
2. Move the lines in `CHANGELOG.md` from "Unreleased" to the new version and
   commit.
3. Run `tool/release.sh`. It stops without the key or the link, runs all checks
   and puts the APK, the AAB and their checksums into `build/release/`.
4. Try the APK on a real phone.
5. `git tag v1.0.1 && git push origin main v1.0.1`

## GitHub

Create a release from the tag, add the **APK** and `SHA256SUMS.txt`, and copy the
lines from the changelog. If something that
moves the robot changed since the last test with a real one
([ROBOT_TEST.md](ROBOT_TEST.md)), say so there.

Google is introducing
[developer verification](https://developer.android.com/developer-verification)
also for apps outside of Google Play: since 30 September 2026 in Brazil,
Indonesia, Singapore and Thailand, everywhere in 2027. Register the package name
`app.yapwheel.controller` with your key in time.

## Google Play

1. New apps need the **AAB**, not the APK. Accept **Play App Signing**: Google
   keeps the final key, yours is only for uploading. The app from Google Play
   therefore has another signature than the one from GitHub.
2. New apps and updates must target
   [API 36 or higher](https://support.google.com/googleplay/android-developer/answer/11926878).
   This app targets 36. From 37 on the local network needs a permission, see
   [DECISIONS.md](DECISIONS.md).
3. Personal accounts created after 13 November 2023 first need a
   [closed test](https://support.google.com/googleplay/android-developer/answer/14151465)
   with at least 12 testers who stay for 14 days in a row. Invite a few more.
4. **Store entry:** title "Yapwheel: RC Robot Remote". The long description is
   not part of this repository. Title, short description, pictures and
   screenshots must not contain names or graphics of the game. A rejection
   because of trademarks is still possible.
5. **Privacy:** link to `PRIVACY.md` on GitHub.
6. **Data safety:** no data collected, none shared. Voice and commands only go to
   the robot in the local network and are not stored or passed on.
7. **Permissions:** the microphone is for talking through the robot and
   recording sounds, only while a button is used. Network access reaches the
   robot in its own Wi-Fi.
8. **Notes for the review**, because nobody there has the robot:

   > The app controls a toy robot over its own Wi-Fi. No account is needed. To
   > test without the robot, tap "Try without a robot" on the first screen. A
   > simulated robot inside the app then answers: drive with the joystick, hold
   > "Talk", record a sound, take a photo.

## iPhone

There is no App Store version. [README.md](../README.md) explains how to install
the app with your own Apple ID. `flutter build ios --release --no-codesign`
checks that it builds.
