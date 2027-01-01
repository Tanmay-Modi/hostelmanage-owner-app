import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostelmanage_owner/core/l10n/l10n.dart';
import 'package:hostelmanage_owner/core/l10n/language_provider.dart';
import 'package:hostelmanage_owner/core/l10n/strings_gu.dart';
import 'package:hostelmanage_owner/core/l10n/strings_hi.dart';
import 'package:hostelmanage_owner/core/theme/app_theme.dart';
import 'package:hostelmanage_owner/features/auth/screens/phone_login_screen.dart';
import 'package:hostelmanage_owner/features/settings/widgets/language_picker.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    L10n.current = AppLanguage.english;
  });
  tearDown(() => L10n.current = AppLanguage.english);

  final tables = {'Hindi': kStringsHi, 'Gujarati': kStringsGu};

  test('every text in the source has a Hindi and a Gujarati translation', () {
    final call = RegExp(r"""\btr\(\s*(?:[^'"()]*\?\s*)?('(?:[^'\\]|\\.)*'|"(?:[^"\\]|\\.)*")""");
    final texts = <String>{};
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      for (final m in call.allMatches(file.readAsStringSync())) {
        final raw = m[1]!.substring(1, m[1]!.length - 1);
        if (RegExp(r'(^|[^\\])\$').hasMatch(raw)) continue; // built while running
        final text = raw.replaceAll(r'\n', '\n').replaceAllMapped(RegExp(r'\\(.)'), (e) => e[1]!);
        if (RegExp('[A-Za-z]').hasMatch(text)) texts.add(text);
      }
    }
    expect(texts.length, greaterThan(1000));
    for (final MapEntry(key: name, value: table) in tables.entries) {
      expect(texts.where((t) => !table.containsKey(t)), isEmpty, reason: 'missing in $name');
    }
  });

  test('translations only use the placeholders of the English text', () {
    final placeholder = RegExp(r'\{\d+\}');
    Set<String?> of(String s) => {for (final m in placeholder.allMatches(s)) m[0]};
    for (final table in tables.values) {
      for (final e in table.entries) {
        expect(of(e.key).containsAll(of(e.value)), isTrue, reason: e.key);
        expect(e.value.trim(), isNotEmpty, reason: e.key);
      }
    }
  });

  test('tr fills in the values and falls back to English', () {
    expect(tr('Room {0}', ['101']), 'Room 101');
    L10n.current = AppLanguage.hindi;
    expect(tr('Room {0}', ['101']), allOf(contains('101'), isNot(contains('Room'))));
    expect(tr('A text nobody translated {0}', [1]), 'A text nobody translated 1');
  });

  testWidgets('choosing a language changes the open screen and is saved', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      child: Consumer(builder: (context, ref, _) {
        ref.listen(languageProvider, (_, _) => L10n.redraw(context));
        return MaterialApp(theme: AppTheme.lightTheme, home: const PhoneLoginScreen());
      }),
    ));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Welcome back'), findsOneWidget);

    for (final language in [AppLanguage.hindi, AppLanguage.gujarati]) {
      await tester.tap(find.byType(LanguageButton));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text(language.label).last);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final table = language == AppLanguage.hindi ? kStringsHi : kStringsGu;
      expect(find.text('Welcome back'), findsNothing);
      expect(find.text(table['Welcome back']!), findsOneWidget);
      expect(await const FlutterSecureStorage().read(key: 'pref_language'), language.code);
      expect(tester.takeException(), isNull);
    }
  });
}
