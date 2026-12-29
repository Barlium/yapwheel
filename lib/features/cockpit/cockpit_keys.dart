import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../core/input/drive_input.dart';
import '../../session/robot_session.dart';

/// F-06 to F-08: keyboard on tablets. Only real presses and releases count,
/// the system's key repeat is ignored.
class CockpitKeys {
  CockpitKeys(this._session, {required this.onTalk});

  static final _directions = {
    LogicalKeyboardKey.keyW: DriveDirection.forward,
    LogicalKeyboardKey.keyS: DriveDirection.backward,
    LogicalKeyboardKey.keyA: DriveDirection.left,
    LogicalKeyboardKey.keyD: DriveDirection.right,
    LogicalKeyboardKey.arrowUp: DriveDirection.forward,
    LogicalKeyboardKey.arrowDown: DriveDirection.backward,
    LogicalKeyboardKey.arrowLeft: DriveDirection.left,
    LogicalKeyboardKey.arrowRight: DriveDirection.right,
  };

  final RobotSession _session;
  final VoidCallback onTalk;
  final _held = <LogicalKeyboardKey>{};

  KeyEventResult handle(KeyEvent event) {
    if (isEditingText()) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.space) {
      if (event is KeyDownEvent) _session.stopAll();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyT) {
      if (event is KeyDownEvent) onTalk();
      if (event is KeyUpEvent) _session.audio.talkUp();
      return KeyEventResult.handled;
    }
    final direction = _directions[key];
    if (direction == null) return KeyEventResult.ignored;
    if (event is KeyDownEvent) {
      _held.add(key);
      _session.input.keyDown(direction);
    } else if (event is KeyUpEvent) {
      _held.remove(key);
      // W and arrow up mean the same. Both have to be up.
      final stillHeld = _held.any((other) => _directions[other] == direction);
      if (!stillHeld) _session.input.keyUp(direction);
    }
    return KeyEventResult.handled;
  }

  static bool isEditingText() {
    final context = FocusManager.instance.primaryFocus?.context;
    return context?.findAncestorWidgetOfExactType<EditableText>() != null;
  }
}
