import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../session/robot_session.dart';
import '../../ui/look.dart';

enum CameraLook { live, frozen, lost }

/// The live picture. Only this widget rebuilds with each frame.
class CameraView extends StatelessWidget {
  const CameraView({super.key, required this.session, required this.look});

  final RobotSession session;
  final CameraLook look;

  /// Colour matrix that mixes towards grey and darkens.
  static ColorFilter _filter(double saturation, double brightness) {
    const red = .2126, green = .7152, blue = .0722;
    final s = saturation, b = brightness;
    double own(double weight) => (weight + (1 - weight) * s) * b;
    double other(double weight) => (weight - weight * s) * b;
    return ColorFilter.matrix([
      own(red), other(green), other(blue), 0, 0, //
      other(red), own(green), other(blue), 0, 0, //
      other(red), other(green), own(blue), 0, 0, //
      0, 0, 0, 1, 0, //
    ]);
  }

  static final _frozen = _filter(.5, .72);
  static final _lost = _filter(0, .5);

  @override
  Widget build(BuildContext context) {
    final picture = ValueListenableBuilder<ui.Image?>(
      valueListenable: session.camera.image,
      builder: (context, image, _) => RawImage(
        image: image,
        fit: session.settings.value.fillScreen ? BoxFit.cover : BoxFit.contain,
        filterQuality: FilterQuality.medium,
        width: double.infinity,
        height: double.infinity,
      ),
    );
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: ColoredBox(
          color: AppLook.of(context).colors.ink,
          child: switch (look) {
            CameraLook.live => picture,
            CameraLook.frozen => ColorFiltered(
              colorFilter: _frozen,
              child: picture,
            ),
            CameraLook.lost => ColorFiltered(
              colorFilter: _lost,
              child: picture,
            ),
          },
        ),
      ),
    );
  }
}
