import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/language_provider.dart';
import '../../../shared/ui/ui.dart';

/// Lets the user choose English, Hindi or Gujarati. Each language is written
/// in its own script.
Future<void> showLanguagePicker(BuildContext context) => showHmSheet<void>(
      context,
      title: tr('Language'),
      builder: (_) => Consumer(
        builder: (ctx, ref, _) {
          final current = ref.watch(languageProvider);
          return HmList(inSheet: true, inset: 14, children: [
            for (final language in AppLanguage.values)
              HmCheckRow(
                radio: true,
                checked: language == current,
                onTap: () {
                  ref.read(languageProvider.notifier).select(language);
                  Navigator.of(ctx).pop();
                },
                child: Text(language.label, style: T.body(ctx)),
              ),
          ]);
        },
      ),
    );

/// Shows the current language and opens the picker; for the screens before
/// signing in.
class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => HmChip(
        label: ref.watch(languageProvider).label,
        icon: 'globe',
        onTap: () => showLanguagePicker(context),
      );
}
