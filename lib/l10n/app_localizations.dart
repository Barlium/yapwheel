import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('de'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Yapwheel'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Unofficial remote control app for a one-wheeled RC robot: drive it, see through its camera and talk through it.'**
  String get appTagline;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get ok;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @startTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch on the robot and connect'**
  String get startTitle;

  /// No description provided for @switchStep.
  ///
  /// In en, this message translates to:
  /// **'Switch on the robot'**
  String get switchStep;

  /// No description provided for @switchRun.
  ///
  /// In en, this message translates to:
  /// **'1 / Run'**
  String get switchRun;

  /// No description provided for @switchRunTitle.
  ///
  /// In en, this message translates to:
  /// **'Drive'**
  String get switchRunTitle;

  /// No description provided for @switchRunHint.
  ///
  /// In en, this message translates to:
  /// **'Stand it upright'**
  String get switchRunHint;

  /// No description provided for @switchOn.
  ///
  /// In en, this message translates to:
  /// **'2 / On'**
  String get switchOn;

  /// No description provided for @switchOnTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera only'**
  String get switchOnTitle;

  /// No description provided for @switchOnHint.
  ///
  /// In en, this message translates to:
  /// **'Stays in place'**
  String get switchOnHint;

  /// No description provided for @wifiStep.
  ///
  /// In en, this message translates to:
  /// **'The robot’s Wi-Fi'**
  String get wifiStep;

  /// No description provided for @wifiStepHint.
  ///
  /// In en, this message translates to:
  /// **'Its name usually starts with CL4P-TP. “No internet” is normal.'**
  String get wifiStepHint;

  /// No description provided for @openWifiSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Wi-Fi settings'**
  String get openWifiSettings;

  /// No description provided for @addressStep.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressStep;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @tryWithoutRobot.
  ///
  /// In en, this message translates to:
  /// **'Try without a robot'**
  String get tryWithoutRobot;

  /// No description provided for @wifiGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the robot’s Wi-Fi'**
  String get wifiGuideTitle;

  /// No description provided for @wifiGuideText.
  ///
  /// In en, this message translates to:
  /// **'Open Settings, tap Wi-Fi, choose CL4P-TP.'**
  String get wifiGuideText;

  /// No description provided for @wifiSettingsFailed.
  ///
  /// In en, this message translates to:
  /// **'The Wi-Fi settings cannot be opened. Please open them yourself.'**
  String get wifiSettingsFailed;

  /// No description provided for @connectingTitle.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get connectingTitle;

  /// No description provided for @stepControl.
  ///
  /// In en, this message translates to:
  /// **'Controls'**
  String get stepControl;

  /// No description provided for @stepControlBusy.
  ///
  /// In en, this message translates to:
  /// **'Setting up the connection'**
  String get stepControlBusy;

  /// No description provided for @stepControlDone.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get stepControlDone;

  /// No description provided for @stepStatus.
  ///
  /// In en, this message translates to:
  /// **'Status from the robot'**
  String get stepStatus;

  /// No description provided for @stepStatusBusy.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the first message'**
  String get stepStatusBusy;

  /// No description provided for @stepStatusIdle.
  ///
  /// In en, this message translates to:
  /// **'Comes next'**
  String get stepStatusIdle;

  /// No description provided for @stepStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get stepStatusDone;

  /// No description provided for @stepCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get stepCamera;

  /// No description provided for @stepCameraIdle.
  ///
  /// In en, this message translates to:
  /// **'Starts afterwards'**
  String get stepCameraIdle;

  /// No description provided for @stepCameraBusy.
  ///
  /// In en, this message translates to:
  /// **'Starting'**
  String get stepCameraBusy;

  /// No description provided for @stepCameraDone.
  ///
  /// In en, this message translates to:
  /// **'Picture is here'**
  String get stepCameraDone;

  /// No description provided for @stepDoneLabel.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get stepDoneLabel;

  /// No description provided for @stepBusyLabel.
  ///
  /// In en, this message translates to:
  /// **'in progress'**
  String get stepBusyLabel;

  /// No description provided for @stepIdleLabel.
  ///
  /// In en, this message translates to:
  /// **'not started'**
  String get stepIdleLabel;

  /// No description provided for @connectingHint.
  ///
  /// In en, this message translates to:
  /// **'Driving is unlocked once the robot reports its status.'**
  String get connectingHint;

  /// No description provided for @connectingSlow.
  ///
  /// In en, this message translates to:
  /// **'The robot answers but sends no status. Check the switch and stand the robot upright. You can keep waiting.'**
  String get connectingSlow;

  /// No description provided for @failureTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get failureTitle;

  /// No description provided for @failureText.
  ///
  /// In en, this message translates to:
  /// **'No robot answers at {host}.'**
  String failureText({required String host});

  /// No description provided for @failureLost.
  ///
  /// In en, this message translates to:
  /// **'The connection to {host} was lost.'**
  String failureLost({required String host});

  /// No description provided for @helpWifi.
  ///
  /// In en, this message translates to:
  /// **'Are you on the robot’s Wi-Fi?'**
  String get helpWifi;

  /// No description provided for @helpWifiText.
  ///
  /// In en, this message translates to:
  /// **'You cannot reach it from another network.'**
  String get helpWifiText;

  /// No description provided for @helpSwitch.
  ///
  /// In en, this message translates to:
  /// **'Is the switch on 1 or 2?'**
  String get helpSwitch;

  /// No description provided for @helpSwitchText.
  ///
  /// In en, this message translates to:
  /// **'On 1 it switches itself off unless it stands upright.'**
  String get helpSwitchText;

  /// No description provided for @helpPermission.
  ///
  /// In en, this message translates to:
  /// **'May Yapwheel use the local network?'**
  String get helpPermission;

  /// No description provided for @helpPermissionText.
  ///
  /// In en, this message translates to:
  /// **'iPhone: Settings, Privacy, Local Network.'**
  String get helpPermissionText;

  /// No description provided for @helpOther.
  ///
  /// In en, this message translates to:
  /// **'Is another device connected?'**
  String get helpOther;

  /// No description provided for @helpOtherText.
  ///
  /// In en, this message translates to:
  /// **'Close the control app there and try again.'**
  String get helpOtherText;

  /// No description provided for @showDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'View diagnostics'**
  String get showDiagnostics;

  /// No description provided for @connectAgain.
  ///
  /// In en, this message translates to:
  /// **'Connect again'**
  String get connectAgain;

  /// No description provided for @statusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get statusConnected;

  /// No description provided for @statusLost.
  ///
  /// In en, this message translates to:
  /// **'No signal'**
  String get statusLost;

  /// No description provided for @statusPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get statusPractice;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @battery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get battery;

  /// No description provided for @wifi.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi'**
  String get wifi;

  /// No description provided for @batteryValue.
  ///
  /// In en, this message translates to:
  /// **'~{percent}%'**
  String batteryValue({required int percent});

  /// No description provided for @batterySemantics.
  ///
  /// In en, this message translates to:
  /// **'Battery about {percent} percent'**
  String batterySemantics({required int percent});

  /// No description provided for @batteryUnknown.
  ///
  /// In en, this message translates to:
  /// **'Battery unknown'**
  String get batteryUnknown;

  /// No description provided for @wifiSemantics.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi signal {wifi} of 6'**
  String wifiSemantics({required int wifi});

  /// No description provided for @wifiUnknown.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi signal unknown'**
  String get wifiUnknown;

  /// No description provided for @unknownValue.
  ///
  /// In en, this message translates to:
  /// **'–'**
  String get unknownValue;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Save photo'**
  String get takePhoto;

  /// No description provided for @photoSaved.
  ///
  /// In en, this message translates to:
  /// **'Photo saved'**
  String get photoSaved;

  /// No description provided for @photoDenied.
  ///
  /// In en, this message translates to:
  /// **'Yapwheel may not save photos. Allow it in your phone’s settings.'**
  String get photoDenied;

  /// No description provided for @photoFull.
  ///
  /// In en, this message translates to:
  /// **'No space for the photo. Free some up and try again.'**
  String get photoFull;

  /// No description provided for @photoFailed.
  ///
  /// In en, this message translates to:
  /// **'The photo was not saved. Try again.'**
  String get photoFailed;

  /// No description provided for @driveSettings.
  ///
  /// In en, this message translates to:
  /// **'Drive settings'**
  String get driveSettings;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @talk.
  ///
  /// In en, this message translates to:
  /// **'Talk'**
  String get talk;

  /// No description provided for @talkHint.
  ///
  /// In en, this message translates to:
  /// **'Hold to talk through the robot'**
  String get talkHint;

  /// No description provided for @talkNotice.
  ///
  /// In en, this message translates to:
  /// **'Your voice comes out of the robot. Release to stop.'**
  String get talkNotice;

  /// No description provided for @sounds.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get sounds;

  /// No description provided for @soundNotice.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is playing on the robot.'**
  String soundNotice({required String name});

  /// No description provided for @speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speed;

  /// No description provided for @modeJoystick.
  ///
  /// In en, this message translates to:
  /// **'Joystick'**
  String get modeJoystick;

  /// No description provided for @modeArrows.
  ///
  /// In en, this message translates to:
  /// **'Arrows'**
  String get modeArrows;

  /// No description provided for @modeTilt.
  ///
  /// In en, this message translates to:
  /// **'Tilt'**
  String get modeTilt;

  /// No description provided for @forward.
  ///
  /// In en, this message translates to:
  /// **'Forwards'**
  String get forward;

  /// No description provided for @backward.
  ///
  /// In en, this message translates to:
  /// **'Backwards'**
  String get backward;

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// No description provided for @right.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get right;

  /// No description provided for @tiltHold.
  ///
  /// In en, this message translates to:
  /// **'Hold and\ntilt your phone'**
  String get tiltHold;

  /// No description provided for @tiltHoldSemantics.
  ///
  /// In en, this message translates to:
  /// **'Hold and tilt your phone'**
  String get tiltHoldSemantics;

  /// No description provided for @tiltMissing.
  ///
  /// In en, this message translates to:
  /// **'This device has no motion sensor. Use joystick or arrows.'**
  String get tiltMissing;

  /// No description provided for @cameraFrozen.
  ///
  /// In en, this message translates to:
  /// **'Camera picture frozen for {seconds} s. Controls still work.'**
  String cameraFrozen({required int seconds});

  /// No description provided for @cameraWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the camera picture. You can already drive.'**
  String get cameraWaiting;

  /// No description provided for @lostTitle.
  ///
  /// In en, this message translates to:
  /// **'The robot is not responding'**
  String get lostTitle;

  /// No description provided for @lostText.
  ///
  /// In en, this message translates to:
  /// **'Driving is locked. You can drive on as soon as a status arrives again.'**
  String get lostText;

  /// No description provided for @reconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting'**
  String get reconnecting;

  /// No description provided for @micReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone'**
  String get micReasonTitle;

  /// No description provided for @micReasonTalk.
  ///
  /// In en, this message translates to:
  /// **'To play your voice through the robot, Yapwheel needs the microphone. The sound only goes to the robot.'**
  String get micReasonTalk;

  /// No description provided for @micReasonRecord.
  ///
  /// In en, this message translates to:
  /// **'To record, Yapwheel needs the microphone. The recording stays on this device.'**
  String get micReasonRecord;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @micDenied.
  ///
  /// In en, this message translates to:
  /// **'Talking needs the microphone. Everything else keeps working.'**
  String get micDenied;

  /// No description provided for @micBlocked.
  ///
  /// In en, this message translates to:
  /// **'The microphone is blocked. Allow it in your phone’s settings.'**
  String get micBlocked;

  /// No description provided for @micBusy.
  ///
  /// In en, this message translates to:
  /// **'The microphone is not available right now. Close other apps that use it.'**
  String get micBusy;

  /// No description provided for @micLost.
  ///
  /// In en, this message translates to:
  /// **'The microphone was interrupted. Press Talk again.'**
  String get micLost;

  /// No description provided for @audioSendFailed.
  ///
  /// In en, this message translates to:
  /// **'The sound does not reach the robot. Check the connection.'**
  String get audioSendFailed;

  /// No description provided for @openAppSettings.
  ///
  /// In en, this message translates to:
  /// **'Open phone settings'**
  String get openAppSettings;

  /// No description provided for @soundsIntro.
  ///
  /// In en, this message translates to:
  /// **'The robot plays your own recordings through its speaker.'**
  String get soundsIntro;

  /// No description provided for @soundsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sounds yet. Record one or import an audio file.'**
  String get soundsEmpty;

  /// No description provided for @soundPlay.
  ///
  /// In en, this message translates to:
  /// **'Play {name}'**
  String soundPlay({required String name});

  /// No description provided for @soundStop.
  ///
  /// In en, this message translates to:
  /// **'Stop {name}'**
  String soundStop({required String name});

  /// No description provided for @soundMore.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String soundMore({required String name});

  /// No description provided for @soundRemaining.
  ///
  /// In en, this message translates to:
  /// **'Playing, {seconds} s left'**
  String soundRemaining({required int seconds});

  /// No description provided for @soundLength.
  ///
  /// In en, this message translates to:
  /// **'{length} s'**
  String soundLength({required String length});

  /// No description provided for @soundNeedsRobot.
  ///
  /// In en, this message translates to:
  /// **'Connect the robot to play sounds.'**
  String get soundNeedsRobot;

  /// No description provided for @volume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volume;

  /// No description provided for @percentValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String percentValue({required int percent});

  /// No description provided for @importFile.
  ///
  /// In en, this message translates to:
  /// **'Import file'**
  String get importFile;

  /// No description provided for @recordNew.
  ///
  /// In en, this message translates to:
  /// **'Record new'**
  String get recordNew;

  /// No description provided for @recording.
  ///
  /// In en, this message translates to:
  /// **'Recording, {seconds} s'**
  String recording({required int seconds});

  /// No description provided for @recordStop.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get recordStop;

  /// No description provided for @recordingName.
  ///
  /// In en, this message translates to:
  /// **'Recording {count}'**
  String recordingName({required int count});

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @soundName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get soundName;

  /// No description provided for @nameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get nameEmpty;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String deleteTitle({required String name});

  /// No description provided for @deleteText.
  ///
  /// In en, this message translates to:
  /// **'The sound will be gone.'**
  String get deleteText;

  /// No description provided for @importRunning.
  ///
  /// In en, this message translates to:
  /// **'Converting “{name}”'**
  String importRunning({required String name});

  /// No description provided for @importProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get importProgress;

  /// No description provided for @wavUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This file cannot be converted here. Try MP3, M4A or WAV.'**
  String get wavUnsupported;

  /// No description provided for @wavBroken.
  ///
  /// In en, this message translates to:
  /// **'The file is damaged. Use another one.'**
  String get wavBroken;

  /// No description provided for @wavEmpty.
  ///
  /// In en, this message translates to:
  /// **'There is no sound in the file.'**
  String get wavEmpty;

  /// No description provided for @wavTooLong.
  ///
  /// In en, this message translates to:
  /// **'The sound is too long. 60 seconds at most.'**
  String get wavTooLong;

  /// No description provided for @wavTooBig.
  ///
  /// In en, this message translates to:
  /// **'The file is too big. 50 MB at most.'**
  String get wavTooBig;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'The file cannot be read. Try another one.'**
  String get importFailed;

  /// No description provided for @storageFull.
  ///
  /// In en, this message translates to:
  /// **'No space left. Delete a sound or free up space on your device.'**
  String get storageFull;

  /// No description provided for @recordTooShort.
  ///
  /// In en, this message translates to:
  /// **'The recording was too short. Try again.'**
  String get recordTooShort;

  /// No description provided for @driveSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Driving and talking'**
  String get driveSettingsTitle;

  /// No description provided for @controlMode.
  ///
  /// In en, this message translates to:
  /// **'Controls'**
  String get controlMode;

  /// No description provided for @speedOf.
  ///
  /// In en, this message translates to:
  /// **'{value} of {max}'**
  String speedOf({required int max, required int value});

  /// No description provided for @speedLimit.
  ///
  /// In en, this message translates to:
  /// **'Speed limit'**
  String get speedLimit;

  /// No description provided for @speedLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Child-safe: the slider goes no higher.'**
  String get speedLimitHint;

  /// No description provided for @talkLevel.
  ///
  /// In en, this message translates to:
  /// **'Talk volume'**
  String get talkLevel;

  /// No description provided for @talkLevelHint.
  ///
  /// In en, this message translates to:
  /// **'Turn it down if it whistles.'**
  String get talkLevelHint;

  /// No description provided for @leftHanded.
  ///
  /// In en, this message translates to:
  /// **'Left-handed'**
  String get leftHanded;

  /// No description provided for @leftHandedHint.
  ///
  /// In en, this message translates to:
  /// **'Joystick on the right, Talk on the left'**
  String get leftHandedHint;

  /// No description provided for @haptics.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get haptics;

  /// No description provided for @hapticsHint.
  ///
  /// In en, this message translates to:
  /// **'When you set off, stop or get locked'**
  String get hapticsHint;

  /// No description provided for @invertThrottle.
  ///
  /// In en, this message translates to:
  /// **'Invert throttle'**
  String get invertThrottle;

  /// No description provided for @invertThrottleHint.
  ///
  /// In en, this message translates to:
  /// **'Swap forwards and backwards'**
  String get invertThrottleHint;

  /// No description provided for @invertSteering.
  ///
  /// In en, this message translates to:
  /// **'Invert steering'**
  String get invertSteering;

  /// No description provided for @invertSteeringHint.
  ///
  /// In en, this message translates to:
  /// **'Swap left and right'**
  String get invertSteeringHint;

  /// No description provided for @robotAddress.
  ///
  /// In en, this message translates to:
  /// **'Robot address'**
  String get robotAddress;

  /// No description provided for @robotAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Only change it if yours has a different one.'**
  String get robotAddressHint;

  /// No description provided for @addressEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter an address.'**
  String get addressEmpty;

  /// No description provided for @addressInvalid.
  ///
  /// In en, this message translates to:
  /// **'Address or name only, without port, slash or spaces.'**
  String get addressInvalid;

  /// No description provided for @addressLocked.
  ///
  /// In en, this message translates to:
  /// **'Disconnect first to change it.'**
  String get addressLocked;

  /// No description provided for @autoConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect automatically'**
  String get autoConnect;

  /// No description provided for @autoConnectHint.
  ///
  /// In en, this message translates to:
  /// **'As soon as you are on the robot’s Wi-Fi'**
  String get autoConnectHint;

  /// No description provided for @fillScreen.
  ///
  /// In en, this message translates to:
  /// **'Picture fills the screen'**
  String get fillScreen;

  /// No description provided for @fillScreenHint.
  ///
  /// In en, this message translates to:
  /// **'Edges are cut off'**
  String get fillScreenHint;

  /// No description provided for @look.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get look;

  /// No description provided for @lookClear.
  ///
  /// In en, this message translates to:
  /// **'Clean'**
  String get lookClear;

  /// No description provided for @lookComic.
  ///
  /// In en, this message translates to:
  /// **'Comic'**
  String get lookComic;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as device'**
  String get languageSystem;

  /// No description provided for @languageGerman.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get languageGerman;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @practiceMode.
  ///
  /// In en, this message translates to:
  /// **'Practice mode'**
  String get practiceMode;

  /// No description provided for @practiceHint.
  ///
  /// In en, this message translates to:
  /// **'Without a robot'**
  String get practiceHint;

  /// No description provided for @practiceFailed.
  ///
  /// In en, this message translates to:
  /// **'Practice mode does not start. Close the app and try again.'**
  String get practiceFailed;

  /// No description provided for @diagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get diagnostics;

  /// No description provided for @legal.
  ///
  /// In en, this message translates to:
  /// **'Licences and privacy'**
  String get legal;

  /// No description provided for @openSource.
  ///
  /// In en, this message translates to:
  /// **'Free and open source'**
  String get openSource;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get sourceCode;

  /// No description provided for @sourceOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'The robot’s Wi-Fi has no internet'**
  String get sourceOfflineTitle;

  /// No description provided for @sourceOfflineText.
  ///
  /// In en, this message translates to:
  /// **'The page loads once you are back on a network with internet.'**
  String get sourceOfflineText;

  /// No description provided for @openAnyway.
  ///
  /// In en, this message translates to:
  /// **'Open anyway'**
  String get openAnyway;

  /// No description provided for @linkFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The browser does not open'**
  String get linkFailedTitle;

  /// No description provided for @linkFailedText.
  ///
  /// In en, this message translates to:
  /// **'Copy the address and open it yourself: {url}'**
  String linkFailedText({required String url});

  /// No description provided for @copyAddress.
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get copyAddress;

  /// No description provided for @unofficial.
  ///
  /// In en, this message translates to:
  /// **'Unofficial app. Not a product of Gearbox or 2K.'**
  String get unofficial;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get licenses;

  /// No description provided for @licenseIntro.
  ///
  /// In en, this message translates to:
  /// **'Parts of the logic come from an MIT-licensed Python program by zuiko9'**
  String get licenseIntro;

  /// No description provided for @licensePackages.
  ///
  /// In en, this message translates to:
  /// **'Other packages'**
  String get licensePackages;

  /// No description provided for @licenseFonts.
  ///
  /// In en, this message translates to:
  /// **'Fonts Gabarito, Figtree, Anton and Oswald'**
  String get licenseFonts;

  /// No description provided for @licensePython.
  ///
  /// In en, this message translates to:
  /// **'Python program'**
  String get licensePython;

  /// No description provided for @diagTcp.
  ///
  /// In en, this message translates to:
  /// **'TCP {port}'**
  String diagTcp({required int port});

  /// No description provided for @diagHttp.
  ///
  /// In en, this message translates to:
  /// **'HTTP {port}'**
  String diagHttp({required int port});

  /// No description provided for @diagUdp.
  ///
  /// In en, this message translates to:
  /// **'UDP {port}'**
  String diagUdp({required int port});

  /// No description provided for @diagStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get diagStatus;

  /// No description provided for @diagStatusAge.
  ///
  /// In en, this message translates to:
  /// **'last {age} s ago'**
  String diagStatusAge({required String age});

  /// No description provided for @diagStatusNever.
  ///
  /// In en, this message translates to:
  /// **'none yet'**
  String get diagStatusNever;

  /// No description provided for @diagFresh.
  ///
  /// In en, this message translates to:
  /// **'Fresh'**
  String get diagFresh;

  /// No description provided for @diagStale.
  ///
  /// In en, this message translates to:
  /// **'Stale'**
  String get diagStale;

  /// No description provided for @diagNone.
  ///
  /// In en, this message translates to:
  /// **'–'**
  String get diagNone;

  /// No description provided for @diagDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get diagDisconnected;

  /// No description provided for @diagConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get diagConnecting;

  /// No description provided for @diagFps.
  ///
  /// In en, this message translates to:
  /// **'{fps} fps'**
  String diagFps({required int fps});

  /// No description provided for @diagReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get diagReady;

  /// No description provided for @diagTalking.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get diagTalking;

  /// No description provided for @diagLastStatus.
  ///
  /// In en, this message translates to:
  /// **'Last status packet'**
  String get diagLastStatus;

  /// No description provided for @diagLastSent.
  ///
  /// In en, this message translates to:
  /// **'Last sent'**
  String get diagLastSent;

  /// No description provided for @diagNoPacket.
  ///
  /// In en, this message translates to:
  /// **'No packet yet'**
  String get diagNoPacket;

  /// No description provided for @diagStatusDecoded.
  ///
  /// In en, this message translates to:
  /// **'Battery {battery}%, Wi-Fi {wifi} of 6'**
  String diagStatusDecoded({required int battery, required int wifi});

  /// No description provided for @diagStatusOdd.
  ///
  /// In en, this message translates to:
  /// **'Battery byte {battery}, Wi-Fi byte {wifi}'**
  String diagStatusOdd({required int battery, required int wifi});

  /// No description provided for @diagStandstill.
  ///
  /// In en, this message translates to:
  /// **'Standing still'**
  String get diagStandstill;

  /// No description provided for @diagAxes.
  ///
  /// In en, this message translates to:
  /// **'Throttle {throttle}, steering {steering}'**
  String diagAxes({required int steering, required int throttle});

  /// No description provided for @diagMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get diagMessages;

  /// No description provided for @diagShare.
  ///
  /// In en, this message translates to:
  /// **'Share report'**
  String get diagShare;

  /// No description provided for @diagShareFailed.
  ///
  /// In en, this message translates to:
  /// **'The report cannot be shared.'**
  String get diagShareFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
