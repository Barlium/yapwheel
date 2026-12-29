import 'package:flutter/widgets.dart';

import '../../ui/app_card.dart';
import '../../ui/app_page.dart';
import '../../ui/theme.dart';

/// A long text. Lines that start with `# ` are headings.
class TextScreen extends StatelessWidget {
  const TextScreen({
    super.key,
    required this.title,
    required this.text,
    this.intro,
  });

  final String title;
  final String? intro;
  final Future<String> text;

  @override
  Widget build(BuildContext context) => AppPage(
    title: title,
    children: [
      if (intro case final intro?) Text(intro),
      AppCard(
        child: FutureBuilder(
          future: text,
          builder: (context, snapshot) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              for (final line in (snapshot.data ?? '').trim().split('\n'))
                if (line.startsWith('# '))
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Semantics(
                      header: true,
                      child: Text(line.substring(2), style: AppText.label),
                    ),
                  )
                else if (line.trim().isNotEmpty)
                  Text(line, style: AppText.body.copyWith(fontSize: 15)),
            ],
          ),
        ),
      ),
    ],
  );
}
