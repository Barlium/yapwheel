import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../session/diagnostics.dart';
import '../../ui/app_card.dart';
import '../../ui/app_text.dart';

/// The bytes of one packet in two lines, with their meaning below.
class PacketCard extends StatelessWidget {
  const PacketCard({
    super.key,
    required this.title,
    required this.bytes,
    required this.meaning,
  });

  final String title;
  final Uint8List? bytes;
  final String? meaning;

  @override
  Widget build(BuildContext context) {
    final bytes = this.bytes;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          AppText(title, TextRole.label),
          if (bytes == null)
            AppText(AppLocalizations.of(context).diagNoPacket, TextRole.hint)
          else
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: AppText(
                '${Diagnostics.hex(bytes.sublist(0, bytes.length ~/ 2))}\n'
                '${Diagnostics.hex(bytes.sublist(bytes.length ~/ 2))}',
                TextRole.mono,
              ),
            ),
          if (meaning case final meaning?) AppText(meaning, TextRole.hint),
        ],
      ),
    );
  }
}
