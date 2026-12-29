import 'package:flutter/widgets.dart';

import '../../core/protocol/host_rule.dart';
import '../../data/settings_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_card.dart';
import '../../ui/app_text_field.dart';
import '../../ui/theme.dart';

/// F-01, F-02: saves every valid address at once and explains a wrong one.
class AddressCard extends StatefulWidget {
  const AddressCard({
    super.key,
    required this.settings,
    required this.isLocked,
  });

  final SettingsRepository settings;

  /// The address cannot change under a running connection.
  final bool isLocked;

  @override
  State<AddressCard> createState() => _AddressCardState();
}

class _AddressCardState extends State<AddressCard> {
  late final _text = TextEditingController(text: widget.settings.value.host);
  HostProblem? _problem;

  @override
  void initState() {
    super.initState();
    _text.addListener(_changed);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _changed() {
    // Keyboards like to add a space at the end.
    final host = _text.text.trim();
    final problem = checkHost(host);
    if (problem != _problem) setState(() => _problem = problem);
    final settings = widget.settings;
    if (problem == null && host != settings.value.host) {
      settings.update(settings.value.copyWith(host: host));
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          ExcludeSemantics(
            child: Text(texts.robotAddress, style: AppText.label),
          ),
          AppTextField(
            label: texts.robotAddress,
            controller: _text,
            enabled: !widget.isLocked,
            keyboardType: TextInputType.url,
            error: switch (_problem) {
              HostProblem.empty => texts.addressEmpty,
              HostProblem.invalid => texts.addressInvalid,
              null => null,
            },
          ),
          Text(
            widget.isLocked ? texts.addressLocked : texts.robotAddressHint,
            style: AppText.hint,
          ),
        ],
      ),
    );
  }
}
