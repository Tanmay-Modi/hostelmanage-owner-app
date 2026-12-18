import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostelmanage_owner/core/theme/app_theme.dart';
import 'package:hostelmanage_owner/shared/ui/ui.dart';

/// The "+91" prefix and the typed number must share one line and baseline,
/// on narrow and wide phones.
void main() {
  for (final width in [320.0, 430.0]) {
    testWidgets('+91 and the number sit on one baseline at ${width.toInt()}px', (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = TextEditingController(text: '9825041873');
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: HmPhoneField(controller: controller))),
      ));
      expect(tester.takeException(), isNull);
      final prefix = tester.getRect(find.text('+91'));
      final input = tester.getRect(find.byType(EditableText));
      expect((prefix.center.dy - input.center.dy).abs(), lessThan(2));
      expect(prefix.right, lessThan(input.left));
    });
  }
}
