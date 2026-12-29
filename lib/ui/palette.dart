import 'package:flutter/widgets.dart';

/// All colours of one look, named after what they are for.
class AppPalette {
  const AppPalette({
    required this.ink,
    required this.ground,
    required this.card,
    required this.plate,
    required this.paper,
    required this.muted,
    required this.line,
    required this.amber,
    required this.stop,
    required this.onStop,
    required this.ok,
    required this.error,
    required this.focus,
    required this.focusEdge,
    required this.cockpit,
    required this.bar,
    required this.speedBar,
    required this.tile,
    required this.tileSolid,
    required this.panel,
    required this.panelSolid,
    required this.panelBorder,
    required this.panelActive,
    required this.knob,
    required this.knobHeld,
    required this.talkOn,
    required this.modeOn,
    required this.phoneFill,
    required this.phoneLine,
    required this.batteryFill,
    required this.outlineFill,
    required this.darkButton,
    required this.onDarkButton,
    required this.headerButton,
    required this.onHeaderButton,
    required this.playIdle,
    required this.choiceOn,
    required this.onChoice,
    required this.runPlate,
    required this.runName,
    required this.onPlate,
    required this.field,
    required this.fieldBorder,
    required this.fieldFocus,
    required this.slider,
    required this.sliderTrack,
    required this.sliderLine,
    required this.barSliderTrack,
    required this.switchOn,
    required this.switchOff,
    required this.stepIdle,
  });

  /// Text and lines.
  final Color ink;

  /// Pages, cards on them and cards above the camera picture.
  final Color ground, card, plate;

  /// Light text and icons on dark surfaces.
  final Color paper;
  final Color muted;
  final Color line;

  /// Main action, active state, warnings. Text on it is always [ink].
  final Color amber;

  /// Only for the stop button. Text on it is always [onStop].
  final Color stop, onStop;
  final Color ok;
  final Color error;

  /// Ring around the button that has the keyboard focus.
  final Color focus;

  /// Line around that ring for surfaces of the same colour.
  final Color focusEdge;

  /// Behind the camera picture and the controls in portrait.
  final Color cockpit;

  /// Bars with labels above the picture and the one for the speed in portrait.
  final Color bar, speedBar;

  /// Icon buttons above the picture and below it.
  final Color tile, tileSolid;

  /// Joystick, arrows and tilt button, above the picture and below it.
  final Color panel, panelSolid;
  final Color panelBorder, panelActive;
  final Color knob, knobHeld;
  final Color talkOn;
  final Color modeOn;

  /// The phone on the tilt button.
  final Color phoneFill, phoneLine;
  final Color batteryFill;

  final Color outlineFill;
  final Color darkButton, onDarkButton;
  final Color headerButton, onHeaderButton;
  final Color playIdle;
  final Color choiceOn, onChoice;

  /// The two switch positions on the start screen.
  final Color runPlate, runName, onPlate;

  final Color field, fieldBorder, fieldFocus;
  final Color slider, sliderTrack, sliderLine, barSliderTrack;
  final Color switchOn, switchOff;
  final Color stepIdle;
}
