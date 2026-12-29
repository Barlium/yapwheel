import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/app_card.dart';
import '../../ui/app_page.dart';
import '../../ui/app_rows.dart';
import '../../ui/app_text.dart';
import 'text_screen.dart';

/// N-14 and all licences. Everything is part of the app and readable offline.
class LegalScreen extends StatefulWidget {
  const LegalScreen({super.key, required this.onOpen});

  final void Function(Widget page) onOpen;

  @override
  State<LegalScreen> createState() => _LegalScreenState();
}

class _LegalScreenState extends State<LegalScreen> {
  late final _packages = _loadPackages();

  /// Several packages often share one text, some have more than one.
  static Future<Map<String, List<String>>> _loadPackages() async {
    final result = <String, List<String>>{};
    await for (final entry in LicenseRegistry.licenses) {
      final text = entry.paragraphs.map((part) => part.text).join('\n\n');
      for (final package in entry.packages) {
        (result[package] ??= []).add(text);
      }
    }
    final names = result.keys.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return {for (final name in names) name: result[name]!};
  }

  void _openAsset(String title, String path, {String? intro}) => widget.onOpen(
    TextScreen(title: title, text: rootBundle.loadString(path), intro: intro),
  );

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return AppPage(
      title: texts.legal,
      children: [
        AppCard.rows(
          rows: [
            LinkRow(
              label: texts.privacy,
              onTap: () => _openAsset(
                texts.privacy,
                'assets/privacy/${texts.localeName}.txt',
              ),
            ),
          ],
        ),
        AppCard.rows(
          rows: [
            LinkRow(
              label: texts.licensePython,
              onTap: () => _openAsset(
                texts.licensePython,
                'assets/licenses/python_controller_mit.txt',
                intro: texts.licenseIntro,
              ),
            ),
            LinkRow(
              label: texts.licenseFonts,
              onTap: () => _openAsset(
                texts.licenseFonts,
                'assets/licenses/barlow_ofl.txt',
              ),
            ),
          ],
        ),
        AppText(texts.licensePackages, TextRole.label),
        FutureBuilder(
          future: _packages,
          builder: (context, snapshot) => AppCard.rows(
            rows: [
              for (final MapEntry(key: name, value: parts)
                  in (snapshot.data ?? const {}).entries)
                LinkRow(
                  label: name,
                  onTap: () => widget.onOpen(
                    TextScreen(
                      title: name,
                      text: Future.value(parts.join('\n\n')),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
