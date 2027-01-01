import 'package:flutter/widgets.dart';

import 'strings_gu.dart';
import 'strings_hi.dart';

/// The languages the app can be shown in. [name] is written in the language
/// itself, so everybody can find their own.
enum AppLanguage {
  english('en', 'English'),
  hindi('hi', 'हिन्दी'),
  gujarati('gu', 'ગુજરાતી');

  const AppLanguage(this.code, this.label);

  final String code;
  final String label;

  Locale get locale => Locale(code);

  static AppLanguage fromCode(String? code) => values.firstWhere((l) => l.code == code, orElse: () => english);
}

/// The language used by [tr]. Change it through the language provider, which
/// also saves the choice and redraws the open screens.
abstract final class L10n {
  static AppLanguage current = AppLanguage.english;

  static Map<String, String> _table(AppLanguage language) => switch (language) {
    AppLanguage.english => const {},
    AppLanguage.hindi => kStringsHi,
    AppLanguage.gujarati => kStringsGu,
  };

  /// Rebuilds every widget below [context], constant ones too, so the open
  /// screens change language without losing what the user typed.
  static void redraw(BuildContext context) {
    void visit(Element element) {
      element.markNeedsBuild();
      element.visitChildren(visit);
    }

    (context as Element).visitChildren(visit);
  }
}

final _placeholder = RegExp(r'\{(\d+)\}');

/// [english] in the language of the app. `{0}`, `{1}`… are replaced by [args].
/// Text without a translation stays in English.
///
/// Only for text on the screen: values that are saved, compared or sent to the
/// server must stay as they are.
String tr(String english, [List<Object?> args = const []]) {
  final text = L10n._table(L10n.current)[english] ?? english;
  if (args.isEmpty) return text;
  return text.replaceAllMapped(_placeholder, (m) {
    final i = int.parse(m[1]!);
    return i < args.length ? '${args[i]}' : m[0]!;
  });
}
