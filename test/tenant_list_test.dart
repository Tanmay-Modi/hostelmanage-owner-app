import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostelmanage_owner/core/providers/data_providers.dart';
import 'package:hostelmanage_owner/core/theme/app_theme.dart';
import 'package:hostelmanage_owner/data/models/tenant.dart';
import 'package:hostelmanage_owner/features/tenants/screens/add_edit_tenant_screen.dart';
import 'package:hostelmanage_owner/features/tenants/screens/tenants_screen.dart';
import 'package:hostelmanage_owner/shared/ui/hm_scaffold.dart';
import 'package:hostelmanage_owner/shared/ui/hm_widgets.dart';

Tenant _tenant(String id, String name, String stay) => Tenant.fromJson({
      'id': id,
      'name': name,
      'email': '$id@example.com',
      'phone': '9825041873',
      'kyc_status': 'verified',
      'stay_status': stay,
      'created_at': '2026-06-10',
      'active_booking': stay == 'active' ? {'id': 'b$id', 'room_number': '207', 'check_in': '2026-06-01', 'monthly_rent': 6500} : null,
    });

Future<void> _pump(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(360, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      tenantsProvider.overrideWith((ref) async => [
            _tenant('t1', 'Aarav Sharma', 'active'),
            _tenant('t2', 'Nisha Patel', 'unassigned'),
            _tenant('t3', 'Rohan Mehta', 'checked_out'),
          ]),
      paymentsProvider.overrideWith((ref) async => []),
      bedsProvider.overrideWith((ref) async => []),
      myFirstPropertyIdProvider.overrideWith((ref) async => 'p1'),
    ],
    child: MaterialApp(theme: AppTheme.lightTheme, home: HmTabBarScope(child: screen)),
  ));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

void main() {
  testWidgets('tenant list counts and shows tenants without a bed', (tester) async {
    await _pump(tester, const TenantsScreen());

    expect(find.text('Total tenants'), findsOneWidget);
    expect(find.text('3 total · 0 beds available'), findsWidgets);
    for (final name in ['Aarav Sharma', 'Nisha Patel', 'Rohan Mehta']) {
      expect(find.text(name), findsOneWidget);
    }

    await tester.tap(find.widgetWithText(HeroStat, 'No bed'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Nisha Patel'), findsOneWidget);
    expect(find.text('Aarav Sharma'), findsNothing);
    expect(find.text('Rohan Mehta'), findsNothing);
  });

  testWidgets('add tenant asks for no password and marks KYC optional', (tester) async {
    await _pump(tester, const AddEditTenantScreen());

    expect(find.textContaining('assword'), findsNothing);
    expect(find.textContaining(RegExp('kyc & address \\(optional\\)', caseSensitive: false)), findsOneWidget);
  });
}
