// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Yapwheel';

  @override
  String get appTagline =>
      'Inoffizielle Steuerungs-App für einen RC-Roboter auf einem Rad: fahren, Kamerabild sehen und durch ihn sprechen.';

  @override
  String get back => 'Zurück';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get ok => 'Verstanden';

  @override
  String get save => 'Speichern';

  @override
  String get delete => 'Löschen';

  @override
  String get settings => 'Einstellungen';

  @override
  String get startTitle => 'Roboter einschalten und verbinden';

  @override
  String get switchStep => 'Schalter am Roboter';

  @override
  String get switchRun => '1 / Run';

  @override
  String get switchRunTitle => 'Fahren';

  @override
  String get switchRunHint => 'Aufrecht hinstellen';

  @override
  String get switchOn => '2 / On';

  @override
  String get switchOnTitle => 'Nur Kamera';

  @override
  String get switchOnHint => 'Bleibt stehen';

  @override
  String get wifiStep => 'WLAN des Roboters';

  @override
  String get wifiStepHint =>
      'Der Name beginnt meist mit CL4P-TP. „Kein Internet“ ist normal.';

  @override
  String get openWifiSettings => 'WLAN-Einstellungen öffnen';

  @override
  String get addressStep => 'Adresse';

  @override
  String get change => 'Ändern';

  @override
  String get connect => 'Verbinden';

  @override
  String get tryWithoutRobot => 'Ohne Roboter ausprobieren';

  @override
  String get wifiGuideTitle => 'WLAN des Roboters wählen';

  @override
  String get wifiGuideText =>
      'Einstellungen öffnen, WLAN antippen, CL4P-TP wählen.';

  @override
  String get wifiSettingsFailed =>
      'Die WLAN-Einstellungen lassen sich nicht öffnen. Öffne sie bitte von Hand.';

  @override
  String get connectingTitle => 'Verbinde';

  @override
  String get stepControl => 'Steuerung';

  @override
  String get stepControlBusy => 'Verbindung wird aufgebaut';

  @override
  String get stepControlDone => 'Verbunden';

  @override
  String get stepStatus => 'Status vom Roboter';

  @override
  String get stepStatusBusy => 'Warte auf die erste Meldung';

  @override
  String get stepStatusIdle => 'Kommt danach';

  @override
  String get stepStatusDone => 'Angekommen';

  @override
  String get stepCamera => 'Kamera';

  @override
  String get stepCameraIdle => 'Startet danach';

  @override
  String get stepCameraBusy => 'Startet';

  @override
  String get stepCameraDone => 'Bild ist da';

  @override
  String get stepDoneLabel => 'fertig';

  @override
  String get stepBusyLabel => 'läuft';

  @override
  String get stepIdleLabel => 'offen';

  @override
  String get connectingHint =>
      'Fahren wird erst freigegeben, wenn der Roboter seinen Status meldet.';

  @override
  String get connectingSlow =>
      'Der Roboter antwortet, meldet aber keinen Status. Prüf den Schalter und stell den Roboter aufrecht hin. Du kannst weiter warten.';

  @override
  String get failureTitle => 'Keine Verbindung';

  @override
  String failureText({required String host}) {
    return 'Unter $host antwortet kein Roboter.';
  }

  @override
  String failureLost({required String host}) {
    return 'Die Verbindung zu $host ist abgebrochen.';
  }

  @override
  String get helpWifi => 'Bist du im WLAN des Roboters?';

  @override
  String get helpWifiText =>
      'Verbunden mit einem anderen Netz erreichst du ihn nicht.';

  @override
  String get helpSwitch => 'Ist der Schalter auf 1 oder 2?';

  @override
  String get helpSwitchText =>
      'In Stellung 1 schaltet er sich ab, wenn er nicht aufrecht steht.';

  @override
  String get helpPermission => 'Darf Yapwheel ins lokale Netzwerk?';

  @override
  String get helpPermissionText =>
      'iPhone: Einstellungen, Datenschutz, Lokales Netzwerk.';

  @override
  String get helpOther => 'Ist noch ein Gerät verbunden?';

  @override
  String get helpOtherText =>
      'Beende dort das Steuerprogramm und versuch es noch einmal.';

  @override
  String get showDiagnostics => 'Diagnose ansehen';

  @override
  String get connectAgain => 'Noch einmal verbinden';

  @override
  String get statusConnected => 'Verbunden';

  @override
  String get statusLost => 'Kein Signal';

  @override
  String get statusPractice => 'Übung';

  @override
  String get disconnect => 'Verbindung trennen';

  @override
  String get battery => 'Akku';

  @override
  String get wifi => 'WLAN';

  @override
  String batteryValue({required int percent}) {
    return '~$percent %';
  }

  @override
  String batterySemantics({required int percent}) {
    return 'Akku etwa $percent Prozent';
  }

  @override
  String get batteryUnknown => 'Akku unbekannt';

  @override
  String wifiSemantics({required int wifi}) {
    return 'WLAN-Signal $wifi von 6';
  }

  @override
  String get wifiUnknown => 'WLAN-Signal unbekannt';

  @override
  String get unknownValue => '–';

  @override
  String get takePhoto => 'Foto speichern';

  @override
  String get photoSaved => 'Foto gespeichert';

  @override
  String get photoDenied =>
      'Yapwheel darf keine Fotos speichern. Erlaube es in den Einstellungen des Handys.';

  @override
  String get photoFull =>
      'Kein Speicherplatz für das Foto. Mach etwas Platz und versuch es noch einmal.';

  @override
  String get photoFailed =>
      'Das Foto wurde nicht gespeichert. Versuch es noch einmal.';

  @override
  String get driveSettings => 'Fahreinstellungen';

  @override
  String get stop => 'Stopp';

  @override
  String get talk => 'Sprechen';

  @override
  String get talkHint => 'Gedrückt halten, um durch den Roboter zu sprechen';

  @override
  String get talkNotice =>
      'Deine Stimme kommt aus dem Roboter. Loslassen beendet.';

  @override
  String get sounds => 'Sounds';

  @override
  String soundNotice({required String name}) {
    return '„$name“ läuft auf dem Roboter.';
  }

  @override
  String get speed => 'Tempo';

  @override
  String get modeJoystick => 'Joystick';

  @override
  String get modeArrows => 'Pfeile';

  @override
  String get modeTilt => 'Neigung';

  @override
  String get forward => 'Vorwärts';

  @override
  String get backward => 'Rückwärts';

  @override
  String get left => 'Links';

  @override
  String get right => 'Rechts';

  @override
  String get tiltHold => 'Halten und\nHandy neigen';

  @override
  String get tiltHoldSemantics => 'Halten und Handy neigen';

  @override
  String get tiltMissing =>
      'Dieses Gerät hat keinen Lagesensor. Nimm Joystick oder Pfeile.';

  @override
  String cameraFrozen({required int seconds}) {
    return 'Kamerabild steht seit $seconds s. Steuerung geht weiter.';
  }

  @override
  String get cameraWaiting => 'Warte auf das Kamerabild. Fahren geht schon.';

  @override
  String get lostTitle => 'Roboter meldet sich nicht';

  @override
  String get lostText =>
      'Fahren ist gesperrt. Sobald wieder ein Status ankommt, kannst du weiterfahren.';

  @override
  String get reconnecting => 'Verbindung wird neu aufgebaut';

  @override
  String get micReasonTitle => 'Mikrofon erlauben';

  @override
  String get micReasonTalk =>
      'Damit deine Stimme aus dem Roboter kommt, braucht Yapwheel das Mikrofon. Der Ton geht nur an den Roboter.';

  @override
  String get micReasonRecord =>
      'Zum Aufnehmen braucht Yapwheel das Mikrofon. Die Aufnahme bleibt auf diesem Gerät.';

  @override
  String get continueLabel => 'Weiter';

  @override
  String get micDenied =>
      'Ohne Mikrofon geht Sprechen nicht. Alles andere funktioniert weiter.';

  @override
  String get micBlocked =>
      'Das Mikrofon ist gesperrt. Erlaube es in den Einstellungen des Handys.';

  @override
  String get micBusy =>
      'Das Mikrofon ist gerade nicht verfügbar. Schließ andere Apps, die es benutzen.';

  @override
  String get micLost =>
      'Das Mikrofon wurde unterbrochen. Drück noch einmal auf Sprechen.';

  @override
  String get audioSendFailed =>
      'Der Ton kommt nicht beim Roboter an. Prüf die Verbindung.';

  @override
  String get openAppSettings => 'Einstellungen des Handys öffnen';

  @override
  String get soundsIntro =>
      'Der Roboter spielt deine eigenen Aufnahmen über seinen Lautsprecher ab.';

  @override
  String get soundsEmpty =>
      'Noch keine Sounds. Nimm einen auf oder importiere eine Audiodatei.';

  @override
  String soundPlay({required String name}) {
    return '$name abspielen';
  }

  @override
  String soundStop({required String name}) {
    return '$name anhalten';
  }

  @override
  String soundMore({required String name}) {
    return '$name bearbeiten';
  }

  @override
  String soundRemaining({required int seconds}) {
    return 'Läuft, noch $seconds s';
  }

  @override
  String soundLength({required String length}) {
    return '$length s';
  }

  @override
  String get soundNeedsRobot =>
      'Zum Abspielen muss der Roboter verbunden sein.';

  @override
  String get volume => 'Lautstärke';

  @override
  String percentValue({required int percent}) {
    return '$percent %';
  }

  @override
  String get importFile => 'Datei importieren';

  @override
  String get recordNew => 'Neu aufnehmen';

  @override
  String recording({required int seconds}) {
    return 'Aufnahme läuft, $seconds s';
  }

  @override
  String get recordStop => 'Aufnahme beenden';

  @override
  String recordingName({required int count}) {
    return 'Aufnahme $count';
  }

  @override
  String get rename => 'Umbenennen';

  @override
  String get soundName => 'Name';

  @override
  String get nameEmpty => 'Gib einen Namen ein.';

  @override
  String deleteTitle({required String name}) {
    return '„$name“ löschen?';
  }

  @override
  String get deleteText => 'Der Sound ist danach weg.';

  @override
  String importRunning({required String name}) {
    return '„$name“ wird umgewandelt';
  }

  @override
  String get importProgress => 'Fortschritt';

  @override
  String get wavUnsupported =>
      'Diese Datei lässt sich hier nicht umwandeln. Versuch MP3, M4A oder WAV.';

  @override
  String get wavBroken => 'Die Datei ist beschädigt. Nimm eine andere.';

  @override
  String get wavEmpty => 'In der Datei ist kein Ton.';

  @override
  String get wavTooLong =>
      'Der Sound ist zu lang. Höchstens 60 Sekunden gehen.';

  @override
  String get wavTooBig => 'Die Datei ist zu groß. Höchstens 50 MB gehen.';

  @override
  String get importFailed =>
      'Die Datei lässt sich nicht lesen. Versuch eine andere.';

  @override
  String get storageFull =>
      'Kein Speicherplatz mehr. Lösch einen Sound oder mach Platz auf dem Gerät.';

  @override
  String get recordTooShort =>
      'Die Aufnahme war zu kurz. Versuch es noch einmal.';

  @override
  String get driveSettingsTitle => 'Fahren und Sprechen';

  @override
  String get controlMode => 'Steuerung';

  @override
  String speedOf({required int max, required int value}) {
    return '$value von $max';
  }

  @override
  String get speedLimit => 'Tempo-Grenze';

  @override
  String get speedLimitHint => 'Kindersicher: höher geht der Regler nicht.';

  @override
  String get talkLevel => 'Sprechlautstärke';

  @override
  String get talkLevelHint => 'Bei Pfeifen leiser stellen.';

  @override
  String get leftHanded => 'Für Linkshänder';

  @override
  String get leftHandedHint => 'Joystick rechts, Sprechen links';

  @override
  String get haptics => 'Vibration';

  @override
  String get hapticsHint => 'Beim Anfahren, Stoppen und Sperren';

  @override
  String get invertThrottle => 'Gas umkehren';

  @override
  String get invertThrottleHint => 'Vorwärts und rückwärts tauschen';

  @override
  String get invertSteering => 'Lenkung umkehren';

  @override
  String get invertSteeringHint => 'Links und rechts tauschen';

  @override
  String get robotAddress => 'Adresse des Roboters';

  @override
  String get robotAddressHint => 'Nur ändern, wenn deiner eine andere hat.';

  @override
  String get addressEmpty => 'Gib eine Adresse ein.';

  @override
  String get addressInvalid =>
      'Nur Adresse oder Name, ohne Port, Schrägstrich und Leerzeichen.';

  @override
  String get addressLocked => 'Zum Ändern erst die Verbindung trennen.';

  @override
  String get autoConnect => 'Automatisch verbinden';

  @override
  String get autoConnectHint => 'Sobald du im WLAN des Roboters bist';

  @override
  String get fillScreen => 'Bild füllt den Bildschirm';

  @override
  String get fillScreenHint => 'Ränder werden abgeschnitten';

  @override
  String get look => 'Design';

  @override
  String get lookClear => 'Klar';

  @override
  String get lookComic => 'Comic';

  @override
  String get language => 'Sprache';

  @override
  String get languageSystem => 'Wie Gerät';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get languageEnglish => 'English';

  @override
  String get practiceMode => 'Übungsmodus';

  @override
  String get practiceHint => 'Ohne Roboter';

  @override
  String get practiceFailed =>
      'Der Übungsmodus startet nicht. Schließ die App und versuch es noch einmal.';

  @override
  String get diagnostics => 'Diagnose';

  @override
  String get legal => 'Lizenzen und Datenschutz';

  @override
  String get openSource => 'Kostenlos und quelloffen';

  @override
  String get sourceCode => 'Quellcode';

  @override
  String get sourceOfflineTitle => 'Das Roboter-WLAN hat kein Internet';

  @override
  String get sourceOfflineText =>
      'Die Seite lädt erst, wenn du wieder in einem Netz mit Internet bist.';

  @override
  String get openAnyway => 'Trotzdem öffnen';

  @override
  String get linkFailedTitle => 'Der Browser öffnet sich nicht';

  @override
  String linkFailedText({required String url}) {
    return 'Kopier die Adresse und öffne sie selbst: $url';
  }

  @override
  String get copyAddress => 'Adresse kopieren';

  @override
  String get unofficial =>
      'Inoffizielle App. Kein Produkt von Gearbox oder 2K.';

  @override
  String get privacy => 'Datenschutz';

  @override
  String get licenses => 'Lizenzen';

  @override
  String get licenseIntro =>
      'Teile der Logik stammen aus einem MIT-lizenzierten Python-Programm von zuiko9';

  @override
  String get licensePackages => 'Weitere Pakete';

  @override
  String get licenseFonts => 'Schriften Gabarito, Figtree, Anton und Oswald';

  @override
  String get licensePython => 'Python-Programm';

  @override
  String diagTcp({required int port}) {
    return 'TCP $port';
  }

  @override
  String diagHttp({required int port}) {
    return 'HTTP $port';
  }

  @override
  String diagUdp({required int port}) {
    return 'UDP $port';
  }

  @override
  String get diagStatus => 'Status';

  @override
  String diagStatusAge({required String age}) {
    return 'zuletzt vor $age s';
  }

  @override
  String get diagStatusNever => 'noch keiner';

  @override
  String get diagFresh => 'Aktuell';

  @override
  String get diagStale => 'Veraltet';

  @override
  String get diagNone => '–';

  @override
  String get diagDisconnected => 'Getrennt';

  @override
  String get diagConnecting => 'Verbinde';

  @override
  String diagFps({required int fps}) {
    return '$fps Bilder/s';
  }

  @override
  String get diagReady => 'Bereit';

  @override
  String get diagTalking => 'Sendet';

  @override
  String get diagLastStatus => 'Letztes Statuspaket';

  @override
  String get diagLastSent => 'Zuletzt gesendet';

  @override
  String get diagNoPacket => 'Noch kein Paket';

  @override
  String diagStatusDecoded({required int battery, required int wifi}) {
    return 'Akku $battery %, WLAN $wifi von 6';
  }

  @override
  String diagStatusOdd({required int battery, required int wifi}) {
    return 'Akku-Byte $battery, WLAN-Byte $wifi';
  }

  @override
  String get diagStandstill => 'Stillstand';

  @override
  String diagAxes({required int steering, required int throttle}) {
    return 'Gas $throttle, Lenkung $steering';
  }

  @override
  String get diagMessages => 'Meldungen';

  @override
  String get diagShare => 'Bericht teilen';

  @override
  String get diagShareFailed => 'Der Bericht lässt sich nicht teilen.';
}
