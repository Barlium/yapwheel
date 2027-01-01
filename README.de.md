# Yapwheel

[English](README.md)

Inoffizielle Steuerungs-App für einen RC-Roboter auf einem Rad: fahren,
Kamerabild sehen und durch ihn sprechen.

**Funktioniert mit dem echten Roboter.** Der Betreuer des Projekts hat die
Android-Version im Dezember 2026 mit einem getestet. Wenn du den Roboter hast,
geh bitte trotzdem [docs/ROBOT_TEST.md](docs/ROBOT_TEST.md) durch und schreib
uns, was passiert ist. Andere Handys können sich anders verhalten.

Yapwheel ist kostenlos. Wenn dir die App gefällt, kannst du mir einen Kaffee
ausgeben:

[![Unterstütz mich auf Ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/mossmonaut)

![Cockpit mit Joystick, Kamerabild, Stopp und Sprechen](docs/screenshots/comic_cockpit_joystick.png)

| Verbinden | Hochformat | Sounds | Einstellungen |
|---|---|---|---|
| ![Startbildschirm](docs/screenshots/comic_start.png) | ![Cockpit im Hochformat](docs/screenshots/comic_cockpit_portrait.png) | ![Sounds](docs/screenshots/comic_sounds.png) | ![Einstellungen](docs/screenshots/comic_settings.png) |

Dieselbe App im Design „Klar“, umschaltbar in den Einstellungen:

![Cockpit im Design Klar](docs/screenshots/cockpit_joystick.png)

| Verbinden | Hochformat | Sounds | Einstellungen |
|---|---|---|---|
| ![Startbildschirm](docs/screenshots/start.png) | ![Cockpit im Hochformat](docs/screenshots/cockpit_portrait.png) | ![Sounds](docs/screenshots/sounds.png) | ![Einstellungen](docs/screenshots/settings.png) |

## Was sie kann

- Fahren mit Joystick, Pfeilen, durch Neigen des Handys oder mit Tastatur
- Kamerabild live, Fotos in deine Galerie
- Durch den Roboter sprechen, eigene Aufnahmen und Audiodateien abspielen
  (WAV, MP3, M4A und was dein Gerät sonst noch umwandeln kann)
- Tempo-Grenze für Kinder, Layout für Linkshänder, Deutsch und Englisch
- Zwei Designs: Comic (Standard) und Klar
- Übungsmodus ohne Roboter
- Kein Konto, keine Werbung, kein Tracking, siehe [PRIVACY.md](PRIVACY.md)

## Installieren

### Android 7 oder neuer

1. Öffne auf dem Handy die Seite **Releases** dieses Repositorys und lade die
   Datei mit der Endung `.apk`.
2. Tipp die Datei an. Fragt Android nach, erlaube deinem Browser, Apps zu
   installieren.
3. Tipp auf **Installieren** und öffne **Yapwheel**.

Die App von hier und die aus Google Play haben in der Regel unterschiedliche
Signaturen. Die eine kann die andere nicht aktualisieren: Lösch vorher die alte.
Dabei gehen Einstellungen und Sounds verloren.

### iPhone und iPad mit iOS 15 oder neuer

Du brauchst einen Mac und deine eigene Apple-ID. Die kostenlose reicht.

1. Installier **Xcode** aus dem App Store und
   [Flutter](https://docs.flutter.dev/get-started/install).
2. Lade dieses Repository herunter und öffne ein Terminal in seinem Ordner. Gib
   `flutter pub get` ein, danach `open ios/Runner.xcworkspace`.
3. Wähl in Xcode **Runner**, dann **Signing & Capabilities** und dort deine
   Apple-ID als Team. Meldet Xcode, dass die Kennung vergeben ist, ändere sie,
   zum Beispiel mit deinem Namen am Ende.
4. Schließ das iPhone mit einem Kabel an, vertrau dem Computer und schalte
   **Einstellungen > Datenschutz & Sicherheit > Entwicklermodus** ein.
5. Gib `flutter run --release` ein.
6. Der erste Start wird blockiert. Erlaub ihn unter **Einstellungen > Allgemein >
   VPN & Geräteverwaltung**.

Mit kostenloser Apple-ID signierte Apps laufen **nach 7 Tagen** ab. Wiederhol
dann Schritt 5. Deine Einstellungen bleiben.

## Roboter verbinden

1. Schalte den Roboter ein. Auf **1 / Run** fährt er, halt ihn dabei aufrecht.
   Auf **2 / On** läuft nur die Kamera.
2. Öffne die WLAN-Einstellungen des Handys und wähl das Netz, das mit `CL4P-TP`
   beginnt. Es hat kein Internet, das ist normal. Bleib verbunden, falls Android
   nachfragt.
3. Öffne Yapwheel und tipp auf **Verbinden**.

Fang mit Tempo 1 bis 3 und viel Platz an. **Stopp** ist immer der rote Knopf.
Kein Roboter da? Tipp auf **Ohne Roboter ausprobieren**.

## Selbst bauen

Du brauchst Flutter 3.50.4 (stable).

```bash
flutter pub get
flutter test
flutter build apk --release
```

Ohne eigenen Schlüssel wird die APK mit dem Debug-Schlüssel signiert. Zum
Ausprobieren reicht das, zum Veröffentlichen nicht.

`dart run tool/fake_robot.dart` startet einen simulierten Roboter auf dem
Computer. Im Android-Emulator ist seine Adresse `10.0.2.2`.

## Mitmachen

Lies [CONTRIBUTING.md](CONTRIBUTING.md) (Englisch). Mehr dazu:
[Aufbau](docs/ARCHITECTURE.md), [Protokoll](docs/PROTOCOL.md),
[Funktionen und ihre Tests](docs/FEATURES.md), [Tests](docs/TESTING.md),
[Entscheidungen](docs/DECISIONS.md), [Veröffentlichen](docs/RELEASE.md).

## Rechtliches

Yapwheel ist kein Produkt von Gearbox oder 2K und nicht mit ihnen verbunden. Die
App enthält keine Originalsounds, -grafiken oder -logos. Lizenz:
[MIT](LICENSE), siehe auch [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
