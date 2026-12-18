// Renders key screens with fixture data (test-only) so they can be compared
// side by side with the approved HTML prototype. Run with:
//   flutter test test/visual --update-goldens
// The PNGs land in test/visual/goldens/. Fixture data never ships in the app.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostelmanage_owner/core/providers/auth_providers.dart';
import 'package:hostelmanage_owner/core/providers/data_providers.dart';
import 'package:hostelmanage_owner/core/theme/app_theme.dart';
import 'package:hostelmanage_owner/data/models/bed.dart';
import 'package:hostelmanage_owner/data/models/payment.dart';
import 'package:hostelmanage_owner/data/models/property.dart';
import 'package:hostelmanage_owner/data/models/tenant.dart';
import 'package:hostelmanage_owner/features/auth/screens/phone_login_screen.dart';
import 'package:hostelmanage_owner/features/dashboard/screens/dashboard_screen.dart';
import 'package:hostelmanage_owner/features/more/screens/more_screen.dart';
import 'package:hostelmanage_owner/features/operations/screens/operations_screen.dart';
import 'package:hostelmanage_owner/features/payments/screens/payments_screen.dart';
import 'package:hostelmanage_owner/features/tenants/screens/tenants_screen.dart';
import 'package:hostelmanage_owner/shared/ui/hm_scaffold.dart';

String _d(DateTime d) => d.toIso8601String().split('T').first;

final _now = DateTime.now();
final _m = '${_now.year}-${_now.month.toString().padLeft(2, '0')}';

const _names = [
  ('Aarav Sharma', '207', 6500.0, 'verified', 'paid'),
  ('Aarav Trivedi', '106', 6500.0, 'verified', 'overdue'),
  ('Abhishek Joshi', '301', 9000.0, 'pending', 'due'),
  ('Abhishek Thakkar', 'G04', 6000.0, 'verified', 'paid'),
  ('Aditya Agarwal', '204', 6500.0, 'pending', 'paid'),
  ('Aditya Modi', '108', 6000.0, 'verified', 'paid'),
  ('Akash Shah', '201', 8000.0, 'verified', 'paid'),
];

List<Tenant> _tenants() => [
      for (final (i, t) in _names.indexed)
        Tenant.fromJson({
          'id': 't$i',
          'name': t.$1,
          'email': 'tenant$i@example.com',
          'phone': '98250${(41873 + i).toString()}',
          'kyc_status': t.$4,
          'created_at': '2026-0${(i % 9) + 1}-10',
          'active_booking': {'id': 'b$i', 'room_number': t.$2, 'check_in': '2026-06-01', 'monthly_rent': t.$3},
        }),
    ];

List<Payment> _payments() => [
      for (final (i, t) in _names.indexed)
        Payment.fromJson({
          'id': 'PAY-${1040 + i}',
          'tenant_name': t.$1,
          'room_number': t.$2,
          'amount': t.$3,
          'due_date': t.$5 == 'overdue' ? _d(_now.subtract(const Duration(days: 12))) : _d(DateTime(_now.year, _now.month, 18)),
          'paid_at': t.$5 == 'paid' ? DateTime(_now.year, _now.month, (_now.day - i).clamp(1, 28), 10, 30).toIso8601String() : null,
          'status': t.$5 == 'paid' ? 'paid' : 'pending',
          'status_label': t.$5 == 'paid' ? 'Paid' : 'Pending',
          'payment_method': ['upi', 'cash', 'bank_transfer', 'upi', 'card', 'upi', 'cash'][i],
          'billing_period': _m,
        }),
    ];

List<Bed> _beds() => [for (var i = 0; i < 30; i++) Bed.fromJson({'id': 'bed$i', 'bed_code': 'B$i', 'room_number': '10$i', 'monthly_rent': 6000, 'status': i < 24 ? 'occupied' : 'available'})];

Future<void> _loadFonts() async {
  final bytes = File('assets/fonts/Nunito-Variable.ttf').readAsBytesSync();
  final loader = FontLoader('Nunito')..addFont(Future.value(ByteData.view(bytes.buffer)));
  await loader.load();
}

Future<void> _shoot(WidgetTester tester, Widget screen, String name, {bool dark = false}) async {
  tester.view.physicalSize = const Size(390 * 2, 844 * 2);
  tester.view.devicePixelRatio = 2;
  tester.view.padding = const FakeViewPadding(top: 47 * 2, bottom: 34 * 2);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      tenantsProvider.overrideWith((ref) async => _tenants()),
      paymentsProvider.overrideWith((ref) async => _payments()),
      bedsProvider.overrideWith((ref) async => _beds()),
      myPropertiesProvider.overrideWith((ref) async => [Property.fromJson({'id': 'p1', 'name': 'Sunrise Boys Hostel', 'city': 'Ahmedabad', 'state': 'Gujarat', 'status': 'active', 'total_rooms': 10, 'available_rooms': 3})]),
      notificationsProvider.overrideWith((ref) async => []),
      unreadNotificationCountProvider.overrideWith((ref) async => 3),
      complaintsProvider.overrideWith((ref) async => []),
      gatePassesProvider.overrideWith((ref) async => []),
      kycDocumentsProvider.overrideWith((ref) async => []),
      moveOutRequestsProvider.overrideWith((ref) async => []),
      propertyReportProvider.overrideWith((ref) async => null),
      roomsProvider.overrideWith((ref) async => []),
      staffProvider.overrideWith((ref) async => []),
      foodMenuProvider.overrideWith((ref) async => []),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: HmTabBarScope(child: screen),
    ),
  ));
  // Let futures resolve, SVGs decode and entrance animations finish.
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await tester.pump(const Duration(milliseconds: 400));
  }
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
}

void main() {
  setUpAll(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await _loadFonts();
  });

  testWidgets('tenants (light)', (t) => _shoot(t, const TenantsScreen(), 'tenants_light'));
  testWidgets('tenants (dark)', (t) => _shoot(t, const TenantsScreen(), 'tenants_dark', dark: true));
  testWidgets('payments (light)', (t) => _shoot(t, const PaymentsScreen(), 'payments_light'));
  testWidgets('home (light)', (t) => _shoot(t, const DashboardScreen(), 'home_light'));
  testWidgets('home (dark)', (t) => _shoot(t, const DashboardScreen(), 'home_dark', dark: true));
  testWidgets('operations (light)', (t) => _shoot(t, const OperationsScreen(), 'ops_light'));
  testWidgets('more (light)', (t) => _shoot(t, const MoreScreen(), 'more_light'));
  testWidgets('login (light)', (t) => _shoot(t, const PhoneLoginScreen(), 'login_light'));
}
