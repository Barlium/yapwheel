// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Yapwheel';

  @override
  String get appTagline =>
      'Unofficial remote control app for a one-wheeled RC robot: drive it, see through its camera and talk through it.';

  @override
  String get back => 'Back';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'Got it';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get settings => 'Settings';

  @override
  String get startTitle => 'Switch on the robot and connect';

  @override
  String get switchStep => 'Switch on the robot';

  @override
  String get switchRun => '1 / Run';

  @override
  String get switchRunTitle => 'Drive';

  @override
  String get switchRunHint => 'Stand it upright';

  @override
  String get switchOn => '2 / On';

  @override
  String get switchOnTitle => 'Camera only';

  @override
  String get switchOnHint => 'Stays in place';

  @override
  String get wifiStep => 'The robot’s Wi-Fi';

  @override
  String get wifiStepHint =>
      'Its name usually starts with CL4P-TP. “No internet” is normal.';

  @override
  String get openWifiSettings => 'Open Wi-Fi settings';

  @override
  String get addressStep => 'Address';

  @override
  String get change => 'Change';

  @override
  String get connect => 'Connect';

  @override
  String get tryWithoutRobot => 'Try without a robot';

  @override
  String get wifiGuideTitle => 'Choose the robot’s Wi-Fi';

  @override
  String get wifiGuideText => 'Open Settings, tap Wi-Fi, choose CL4P-TP.';

  @override
  String get wifiSettingsFailed =>
      'The Wi-Fi settings cannot be opened. Please open them yourself.';

  @override
  String get connectingTitle => 'Connecting';

  @override
  String get stepControl => 'Controls';

  @override
  String get stepControlBusy => 'Setting up the connection';

  @override
  String get stepControlDone => 'Connected';

  @override
  String get stepStatus => 'Status from the robot';

  @override
  String get stepStatusBusy => 'Waiting for the first message';

  @override
  String get stepStatusIdle => 'Comes next';

  @override
  String get stepStatusDone => 'Received';

  @override
  String get stepCamera => 'Camera';

  @override
  String get stepCameraIdle => 'Starts afterwards';

  @override
  String get stepCameraBusy => 'Starting';

  @override
  String get stepCameraDone => 'Picture is here';

  @override
  String get stepDoneLabel => 'done';

  @override
  String get stepBusyLabel => 'in progress';

  @override
  String get stepIdleLabel => 'not started';

  @override
  String get connectingHint =>
      'Driving is unlocked once the robot reports its status.';

  @override
  String get connectingSlow =>
      'The robot answers but sends no status. Check the switch and stand the robot upright. You can keep waiting.';

  @override
  String get failureTitle => 'No connection';

  @override
  String failureText({required String host}) {
    return 'No robot answers at $host.';
  }

  @override
  String failureLost({required String host}) {
    return 'The connection to $host was lost.';
  }

  @override
  String get helpWifi => 'Are you on the robot’s Wi-Fi?';

  @override
  String get helpWifiText => 'You cannot reach it from another network.';

  @override
  String get helpSwitch => 'Is the switch on 1 or 2?';

  @override
  String get helpSwitchText =>
      'On 1 it switches itself off unless it stands upright.';

  @override
  String get helpPermission => 'May Yapwheel use the local network?';

  @override
  String get helpPermissionText => 'iPhone: Settings, Privacy, Local Network.';

  @override
  String get helpOther => 'Is another device connected?';

  @override
  String get helpOtherText => 'Close the control app there and try again.';

  @override
  String get showDiagnostics => 'View diagnostics';

  @override
  String get connectAgain => 'Connect again';

  @override
  String get statusConnected => 'Connected';

  @override
  String get statusLost => 'No signal';

  @override
  String get statusPractice => 'Practice';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get battery => 'Battery';

  @override
  String get wifi => 'Wi-Fi';

  @override
  String batteryValue({required int percent}) {
    return '~$percent%';
  }

  @override
  String batterySemantics({required int percent}) {
    return 'Battery about $percent percent';
  }

  @override
  String get batteryUnknown => 'Battery unknown';

  @override
  String wifiSemantics({required int wifi}) {
    return 'Wi-Fi signal $wifi of 6';
  }

  @override
  String get wifiUnknown => 'Wi-Fi signal unknown';

  @override
  String get unknownValue => '–';

  @override
  String get takePhoto => 'Save photo';

  @override
  String get photoSaved => 'Photo saved';

  @override
  String get photoDenied =>
      'Yapwheel may not save photos. Allow it in your phone’s settings.';

  @override
  String get photoFull => 'No space for the photo. Free some up and try again.';

  @override
  String get photoFailed => 'The photo was not saved. Try again.';

  @override
  String get driveSettings => 'Drive settings';

  @override
  String get stop => 'Stop';

  @override
  String get talk => 'Talk';

  @override
  String get talkHint => 'Hold to talk through the robot';

  @override
  String get talkNotice =>
      'Your voice comes out of the robot. Release to stop.';

  @override
  String get sounds => 'Sounds';

  @override
  String soundNotice({required String name}) {
    return '“$name” is playing on the robot.';
  }

  @override
  String get speed => 'Speed';

  @override
  String get modeJoystick => 'Joystick';

  @override
  String get modeArrows => 'Arrows';

  @override
  String get modeTilt => 'Tilt';

  @override
  String get forward => 'Forwards';

  @override
  String get backward => 'Backwards';

  @override
  String get left => 'Left';

  @override
  String get right => 'Right';

  @override
  String get tiltHold => 'Hold and\ntilt your phone';

  @override
  String get tiltHoldSemantics => 'Hold and tilt your phone';

  @override
  String get tiltMissing =>
      'This device has no motion sensor. Use joystick or arrows.';

  @override
  String cameraFrozen({required int seconds}) {
    return 'Camera picture frozen for $seconds s. Controls still work.';
  }

  @override
  String get cameraWaiting =>
      'Waiting for the camera picture. You can already drive.';

  @override
  String get lostTitle => 'The robot is not responding';

  @override
  String get lostText =>
      'Driving is locked. You can drive on as soon as a status arrives again.';

  @override
  String get reconnecting => 'Reconnecting';

  @override
  String get micReasonTitle => 'Allow the microphone';

  @override
  String get micReasonTalk =>
      'To play your voice through the robot, Yapwheel needs the microphone. The sound only goes to the robot.';

  @override
  String get micReasonRecord =>
      'To record, Yapwheel needs the microphone. The recording stays on this device.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get micDenied =>
      'Talking needs the microphone. Everything else keeps working.';

  @override
  String get micBlocked =>
      'The microphone is blocked. Allow it in your phone’s settings.';

  @override
  String get micBusy =>
      'The microphone is not available right now. Close other apps that use it.';

  @override
  String get micLost => 'The microphone was interrupted. Press Talk again.';

  @override
  String get audioSendFailed =>
      'The sound does not reach the robot. Check the connection.';

  @override
  String get openAppSettings => 'Open phone settings';

  @override
  String get soundsIntro =>
      'The robot plays your own recordings through its speaker.';

  @override
  String get soundsEmpty =>
      'No sounds yet. Record one or import an audio file.';

  @override
  String soundPlay({required String name}) {
    return 'Play $name';
  }

  @override
  String soundStop({required String name}) {
    return 'Stop $name';
  }

  @override
  String soundMore({required String name}) {
    return 'Edit $name';
  }

  @override
  String soundRemaining({required int seconds}) {
    return 'Playing, $seconds s left';
  }

  @override
  String soundLength({required String length}) {
    return '$length s';
  }

  @override
  String get soundNeedsRobot => 'Connect the robot to play sounds.';

  @override
  String get volume => 'Volume';

  @override
  String percentValue({required int percent}) {
    return '$percent%';
  }

  @override
  String get importFile => 'Import file';

  @override
  String get recordNew => 'Record new';

  @override
  String recording({required int seconds}) {
    return 'Recording, $seconds s';
  }

  @override
  String get recordStop => 'Stop recording';

  @override
  String recordingName({required int count}) {
    return 'Recording $count';
  }

  @override
  String get rename => 'Rename';

  @override
  String get soundName => 'Name';

  @override
  String get nameEmpty => 'Enter a name.';

  @override
  String deleteTitle({required String name}) {
    return 'Delete “$name”?';
  }

  @override
  String get deleteText => 'The sound will be gone.';

  @override
  String importRunning({required String name}) {
    return 'Converting “$name”';
  }

  @override
  String get importProgress => 'Progress';

  @override
  String get wavUnsupported =>
      'This file cannot be converted here. Try MP3, M4A or WAV.';

  @override
  String get wavBroken => 'The file is damaged. Use another one.';

  @override
  String get wavEmpty => 'There is no sound in the file.';

  @override
  String get wavTooLong => 'The sound is too long. 60 seconds at most.';

  @override
  String get wavTooBig => 'The file is too big. 50 MB at most.';

  @override
  String get importFailed => 'The file cannot be read. Try another one.';

  @override
  String get storageFull =>
      'No space left. Delete a sound or free up space on your device.';

  @override
  String get recordTooShort => 'The recording was too short. Try again.';

  @override
  String get driveSettingsTitle => 'Driving and talking';

  @override
  String get controlMode => 'Controls';

  @override
  String speedOf({required int max, required int value}) {
    return '$value of $max';
  }

  @override
  String get speedLimit => 'Speed limit';

  @override
  String get speedLimitHint => 'Child-safe: the slider goes no higher.';

  @override
  String get talkLevel => 'Talk volume';

  @override
  String get talkLevelHint => 'Turn it down if it whistles.';

  @override
  String get leftHanded => 'Left-handed';

  @override
  String get leftHandedHint => 'Joystick on the right, Talk on the left';

  @override
  String get haptics => 'Vibration';

  @override
  String get hapticsHint => 'When you set off, stop or get locked';

  @override
  String get invertThrottle => 'Invert throttle';

  @override
  String get invertThrottleHint => 'Swap forwards and backwards';

  @override
  String get invertSteering => 'Invert steering';

  @override
  String get invertSteeringHint => 'Swap left and right';

  @override
  String get robotAddress => 'Robot address';

  @override
  String get robotAddressHint => 'Only change it if yours has a different one.';

  @override
  String get addressEmpty => 'Enter an address.';

  @override
  String get addressInvalid =>
      'Address or name only, without port, slash or spaces.';

  @override
  String get addressLocked => 'Disconnect first to change it.';

  @override
  String get autoConnect => 'Connect automatically';

  @override
  String get autoConnectHint => 'As soon as you are on the robot’s Wi-Fi';

  @override
  String get fillScreen => 'Picture fills the screen';

  @override
  String get fillScreenHint => 'Edges are cut off';

  @override
  String get look => 'Design';

  @override
  String get lookClear => 'Clean';

  @override
  String get lookComic => 'Comic';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Same as device';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get languageEnglish => 'English';

  @override
  String get practiceMode => 'Practice mode';

  @override
  String get practiceHint => 'Without a robot';

  @override
  String get practiceFailed =>
      'Practice mode does not start. Close the app and try again.';

  @override
  String get diagnostics => 'Diagnostics';

  @override
  String get legal => 'Licences and privacy';

  @override
  String get openSource => 'Free and open source';

  @override
  String get sourceCode => 'Source code';

  @override
  String get sourceOfflineTitle => 'The robot’s Wi-Fi has no internet';

  @override
  String get sourceOfflineText =>
      'The page loads once you are back on a network with internet.';

  @override
  String get openAnyway => 'Open anyway';

  @override
  String get linkFailedTitle => 'The browser does not open';

  @override
  String linkFailedText({required String url}) {
    return 'Copy the address and open it yourself: $url';
  }

  @override
  String get copyAddress => 'Copy address';

  @override
  String get unofficial => 'Unofficial app. Not a product of Gearbox or 2K.';

  @override
  String get privacy => 'Privacy';

  @override
  String get licenses => 'Licences';

  @override
  String get licenseIntro =>
      'Parts of the logic come from an MIT-licensed Python program by zuiko9';

  @override
  String get licensePackages => 'Other packages';

  @override
  String get licenseFonts => 'Fonts Gabarito, Figtree, Anton and Oswald';

  @override
  String get licensePython => 'Python program';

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
    return 'last $age s ago';
  }

  @override
  String get diagStatusNever => 'none yet';

  @override
  String get diagFresh => 'Fresh';

  @override
  String get diagStale => 'Stale';

  @override
  String get diagNone => '–';

  @override
  String get diagDisconnected => 'Disconnected';

  @override
  String get diagConnecting => 'Connecting';

  @override
  String diagFps({required int fps}) {
    return '$fps fps';
  }

  @override
  String get diagReady => 'Ready';

  @override
  String get diagTalking => 'Sending';

  @override
  String get diagLastStatus => 'Last status packet';

  @override
  String get diagLastSent => 'Last sent';

  @override
  String get diagNoPacket => 'No packet yet';

  @override
  String diagStatusDecoded({required int battery, required int wifi}) {
    return 'Battery $battery%, Wi-Fi $wifi of 6';
  }

  @override
  String diagStatusOdd({required int battery, required int wifi}) {
    return 'Battery byte $battery, Wi-Fi byte $wifi';
  }

  @override
  String get diagStandstill => 'Standing still';

  @override
  String diagAxes({required int steering, required int throttle}) {
    return 'Throttle $throttle, steering $steering';
  }

  @override
  String get diagMessages => 'Messages';

  @override
  String get diagShare => 'Share report';

  @override
  String get diagShareFailed => 'The report cannot be shared.';
}
