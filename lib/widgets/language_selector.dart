import 'package:flag/flag.dart';
import 'package:flutter/material.dart';
import 'package:my_tool_shed/l10n/app_localizations.dart';

class LanguageSelector extends StatelessWidget {
  final Function(Locale) onLocaleChanged;

  const LanguageSelector({
    super.key,
    required this.onLocaleChanged,
  });

  PopupMenuItem<Locale> _buildLanguageItem({
    required Locale locale,
    required String countryCode,
    required String label,
    required String currentLanguageCode,
  }) {
    final isSelected = currentLanguageCode == locale.languageCode;
    return PopupMenuItem<Locale>(
      value: locale,
      child: Row(
        children: [
          Flag.fromString(
            countryCode,
            height: 20,
            width: 30,
            borderRadius: 4,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(label)),
          if (isSelected) const Icon(Icons.check, size: 18),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentCode = Localizations.localeOf(context).languageCode;

    return PopupMenuButton<Locale>(
      icon: const Icon(Icons.language),
      tooltip: l10n.language,
      itemBuilder: (BuildContext context) => <PopupMenuEntry<Locale>>[
        _buildLanguageItem(
          locale: const Locale('en'),
          countryCode: 'US',
          label: l10n.english,
          currentLanguageCode: currentCode,
        ),
        _buildLanguageItem(
          locale: const Locale('nb'),
          countryCode: 'NO',
          label: l10n.norwegian,
          currentLanguageCode: currentCode,
        ),
        _buildLanguageItem(
          locale: const Locale('es'),
          countryCode: 'ES',
          label: l10n.spanish,
          currentLanguageCode: currentCode,
        ),
        _buildLanguageItem(
          locale: const Locale('fr'),
          countryCode: 'FR',
          label: l10n.french,
          currentLanguageCode: currentCode,
        ),
      ],
      onSelected: onLocaleChanged,
    );
  }
}
