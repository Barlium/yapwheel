import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../session/diagnostics.dart';
import '../../ui/app_card.dart';
import '../../ui/theme.dart';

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
          Text(title, style: AppText.label),
          if (bytes == null)
            Text(AppLocalizations.of(context).diagNoPacket, style: AppText.hint)
          else
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '${Diagnostics.hex(bytes.sublist(0, bytes.length ~/ 2))}\n'
                '${Diagnostics.hex(bytes.sublist(bytes.length ~/ 2))}',
                style: AppText.mono,
              ),
            ),
          if (meaning case final meaning?) Text(meaning, style: AppText.hint),
        ],
      ),
    );
  }
}
