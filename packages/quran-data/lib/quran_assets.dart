import 'package:flutter/services.dart';

import 'quran_data.dart';

/// Asset paths as seen from an app that depends on this package.
abstract final class QuranAssets {
  static const uthmani = 'packages/quran_data/source/tanzil/quran-uthmani.txt';
  static const license = 'packages/quran_data/source/tanzil/LICENSE-tanzil.txt';

  /// Loads and validates the bundled Uthmani text.
  static Future<QuranText> load([AssetBundle? bundle]) async =>
      QuranText.parse(await (bundle ?? rootBundle).loadString(uthmani));
}
