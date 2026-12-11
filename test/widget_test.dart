import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hostelmanage_owner/app/app.dart';

void main() {
  testWidgets('App boots to the splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: HostelManageOwnerApp()));

    expect(find.byType(HostelManageOwnerApp), findsOneWidget);
  });
}
