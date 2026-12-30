import '../core/input/drive_input.dart';
import '../core/protocol/host_rule.dart';
import '../core/protocol/protocol_constants.dart';

enum ControlMode { joystick, arrows, tilt }

enum LanguageChoice { system, de, en }

/// The appearance of the whole app.
enum LookChoice { clear, comic }

/// All settings of the user. Always valid: wrong stored values become the
/// default.
class AppSettings {
  const AppSettings({
    this.host = RobotDefaults.host,
    this.strength = 6,
    this.strengthLimit = ControlLayout.maxAxis,
    this.talkLevel = 40,
    this.clipLevel = 40,
    this.chosenMode,
    this.leftHanded = false,
    this.invertThrottle = false,
    this.invertSteering = false,
    this.haptics = true,
    this.autoConnect = true,
    this.fillScreen = true,
    this.look = LookChoice.comic,
    this.language = LanguageChoice.system,
    this.hasConnected = false,
  });

  factory AppSettings.fromStored(Map<String, Object?> stored) {
    const standard = AppSettings();
    int number(String key, int fallback, {int min = 1, int max = 31}) {
      final value = stored[key];
      return value is int && value >= min && value <= max ? value : fallback;
    }

    int level(String key) {
      final value = number(key, 40, min: 10, max: 100);
      return value % 10 == 0 ? value : 40;
    }

    bool flag(String key, bool fallback) {
      final value = stored[key];
      return value is bool ? value : fallback;
    }

    T? choice<T extends Enum>(String key, List<T> values) =>
        values.where((value) => value.name == stored[key]).firstOrNull;

    final host = stored['host'];
    final limit = number('strengthLimit', standard.strengthLimit);
    final strength = number('strength', standard.strength);
    return AppSettings(
      host: host is String && checkHost(host) == null ? host : standard.host,
      strength: strength > limit ? limit : strength,
      strengthLimit: limit,
      talkLevel: level('talkLevel'),
      clipLevel: level('clipLevel'),
      chosenMode: choice('controlMode', ControlMode.values),
      leftHanded: flag('leftHanded', standard.leftHanded),
      invertThrottle: flag('invertThrottle', standard.invertThrottle),
      invertSteering: flag('invertSteering', standard.invertSteering),
      haptics: flag('haptics', standard.haptics),
      autoConnect: flag('autoConnect', standard.autoConnect),
      fillScreen: flag('fillScreen', standard.fillScreen),
      look: choice('look', LookChoice.values) ?? standard.look,
      language: choice('locale', LanguageChoice.values) ?? standard.language,
      hasConnected: flag('hasConnected', standard.hasConnected),
    );
  }

  final String host;
  final int strength;
  final int strengthLimit;
  final int talkLevel;
  final int clipLevel;

  /// Null until the user picked one. Screen readers then start with arrows.
  final ControlMode? chosenMode;
  final bool leftHanded;
  final bool invertThrottle;
  final bool invertSteering;
  final bool haptics;
  final bool autoConnect;
  final bool fillScreen;
  final LookChoice look;
  final LanguageChoice language;

  /// Not a choice of the user: there was a working connection before.
  final bool hasConnected;

  ControlMode controlMode({bool screenReader = false}) =>
      chosenMode ?? (screenReader ? ControlMode.arrows : ControlMode.joystick);

  DriveTuning get tuning => DriveTuning(
    strength: strength,
    limit: strengthLimit,
    invertThrottle: invertThrottle,
    invertSteering: invertSteering,
  );

  Map<String, Object> toStored() => {
    'host': host,
    'strength': strength,
    'strengthLimit': strengthLimit,
    'talkLevel': talkLevel,
    'clipLevel': clipLevel,
    if (chosenMode case final mode?) 'controlMode': mode.name,
    'leftHanded': leftHanded,
    'invertThrottle': invertThrottle,
    'invertSteering': invertSteering,
    'haptics': haptics,
    'autoConnect': autoConnect,
    'fillScreen': fillScreen,
    'look': look.name,
    'locale': language.name,
    if (hasConnected) 'hasConnected': true,
  };

  /// Lowering the limit lowers the speed with it.
  AppSettings copyWith({
    String? host,
    int? strength,
    int? strengthLimit,
    int? talkLevel,
    int? clipLevel,
    ControlMode? chosenMode,
    bool? leftHanded,
    bool? invertThrottle,
    bool? invertSteering,
    bool? haptics,
    bool? autoConnect,
    bool? fillScreen,
    LookChoice? look,
    LanguageChoice? language,
    bool? hasConnected,
  }) {
    final limit = strengthLimit ?? this.strengthLimit;
    final speed = strength ?? this.strength;
    return AppSettings(
      host: host ?? this.host,
      strength: speed > limit ? limit : speed,
      strengthLimit: limit,
      talkLevel: talkLevel ?? this.talkLevel,
      clipLevel: clipLevel ?? this.clipLevel,
      chosenMode: chosenMode ?? this.chosenMode,
      leftHanded: leftHanded ?? this.leftHanded,
      invertThrottle: invertThrottle ?? this.invertThrottle,
      invertSteering: invertSteering ?? this.invertSteering,
      haptics: haptics ?? this.haptics,
      autoConnect: autoConnect ?? this.autoConnect,
      fillScreen: fillScreen ?? this.fillScreen,
      look: look ?? this.look,
      language: language ?? this.language,
      hasConnected: hasConnected ?? this.hasConnected,
    );
  }
}
