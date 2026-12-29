import 'package:flutter/widgets.dart';

import 'tokens.dart';

/// Text styles of the design system. Sizes are taken from the design.
abstract final class AppText {
  static const _barlow = 'Barlow';
  static const _condensed = 'BarlowCondensed';
  static const tabular = [FontFeature.tabularFigures()];

  static const body = TextStyle(
    fontFamily: _barlow,
    fontWeight: FontWeight.w500,
    fontSize: 16,
    height: 1.4,
    color: AppColors.ink,
    decoration: TextDecoration.none,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static final hint = body.copyWith(fontSize: 15, color: AppColors.muted);
  static final lead = body.copyWith(fontSize: 18);
  static final label = body.copyWith(fontSize: 17, fontWeight: FontWeight.w700);
  static final rowTitle = body.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );
  static final button = body.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );
  static final overlay = body.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.paper,
    fontFeatures: tabular,
    height: 1.25,
  );

  static final hero = body.copyWith(
    fontFamily: _condensed,
    fontSize: 44,
    fontWeight: FontWeight.w700,
    height: 1,
  );
  static final title = hero.copyWith(fontSize: 30);
  static final numeral = hero.copyWith(fontSize: 34, height: .9);
  static final stop = hero.copyWith(fontSize: 27, color: AppColors.onStop);
  static final speed = hero.copyWith(
    fontSize: 26,
    color: AppColors.paper,
    fontFeatures: tabular,
  );

  static final mono = body.copyWith(
    fontFamily: 'Menlo',
    fontFamilyFallback: const ['monospace', _barlow],
    fontSize: 15,
    height: 1.6,
  );
}
