import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Accepts a tiny share of different pixels in golden images.
///
/// Other macOS versions smooth the edges of letters slightly differently. The
/// CI runner has another version than the computer that made the images, which
/// changed up to 0.29 % of the pixels. Only the CI uses this; local runs
/// compare exactly.
class TolerantGoldenComparator extends LocalFileComparator {
  TolerantGoldenComparator(super.testFile, {this.tolerance = 0.005});

  /// Highest accepted share of different pixels, from 0 to 1.
  final double tolerance;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    try {
      // A different image size reports 100 % and is never accepted.
      if (result.passed || result.diffPercent <= tolerance) return true;
      throw FlutterError(await generateFailureOutput(result, golden, basedir));
    } finally {
      result.dispose();
    }
  }
}
