import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostelmanage_owner/app/app.dart';
import 'package:hostelmanage_owner/core/network/api_client.dart';
import 'package:hostelmanage_owner/core/providers/auth_providers.dart';
import 'package:hostelmanage_owner/core/services/push_notification_service.dart';
import 'package:hostelmanage_owner/data/models/payment.dart';
import 'package:hostelmanage_owner/data/models/staff.dart';
import 'package:hostelmanage_owner/features/attendance/screens/attendance_screen.dart';
import 'package:hostelmanage_owner/features/auth/screens/phone_login_screen.dart';
import 'package:hostelmanage_owner/features/complaints/screens/complaint_detail_screen.dart';
import 'package:hostelmanage_owner/features/payments/payment_math.dart';
import 'package:hostelmanage_owner/features/profile/screens/change_phone_screen.dart';
import 'package:hostelmanage_owner/features/settings/screens/bank_settings_screen.dart';
import 'package:hostelmanage_owner/features/settings/screens/settings_screen.dart';
import 'package:hostelmanage_owner/features/splash/screens/splash_screen.dart';
import 'package:hostelmanage_owner/features/staff/screens/staff_form_screen.dart';
import 'package:hostelmanage_owner/features/tenants/screens/check_out_screen.dart';
import 'package:hostelmanage_owner/shared/ui/ui.dart';

/// A pretend server: [answers] by `GET /path`, else an empty list.
class _Server implements HttpClientAdapter {
  _Server([this.answers = const {}]);

  final Map<String, Object?> answers;
  final requests = <RequestOptions>[];

  /// Holds back every answer while set.
  Completer<void>? slow;
  int? failWith;

  List<RequestOptions> sent(String method, String path) => requests.where((r) => r.method == method && r.path == path).toList();

  static Map<String, Object?> hostel(String id, String name) =>
      {'id': id, 'name': name, 'city': 'Surat', 'state': 'Gujarat', 'status': 'active', 'total_rooms': 4, 'available_rooms': 1, 'total_beds': 12, 'occupied_beds': 7, 'free_beds': 5, 'is_current': id == 'a'};

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    await slow?.future;
    final data = answers['${options.method} ${options.path}'] ??
        (options.path == '/pg/properties' ? [hostel('a', 'Alpha House'), hostel('b', 'Beta House')] : const []);
    return ResponseBody.fromString(jsonEncode({'success': failWith == null, 'data': data, 'message': 'x'}), failWith ?? 200, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

/// The app has endless animations, so pumpAndSettle never returns.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 14; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _open(WidgetTester tester, _Server server, {Widget? screen, bool settle = true}) async {
  FlutterSecureStorage.setMockInitialValues({
    'owner_auth_token': 'token',
    'owner_session_json': jsonEncode({'id': 'o1', 'name': 'Raj Patel', 'roles': ['ROLE_PG_OWNER']}),
  });
  PushNotificationService.onSignedOut();
  tester.view.physicalSize = const Size(700, 2600); // the test font is very wide
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      apiClientProvider.overrideWith((ref) => ApiClient(tokenProvider: ref.watch(sessionStorageProvider).readToken)..httpClientAdapter = server),
    ],
    child: screen == null ? const HostelManageOwnerApp() : MaterialApp(theme: ThemeData.light(), home: HmTabBarScope(child: screen)),
  ));
  if (settle) await _settle(tester);
}

Payment _payment(String id, {String? tenantId, String name = 'Asha', String status = 'pending', String room = '1'}) => Payment.fromJson({
      'id': id,
      if (tenantId != null) 'tenant_id': tenantId,
      'tenant_name': name,
      'room_number': room,
      'amount': 3000,
      'due_date': '2020-01-05',
      'status': status,
      'billing_period': '2020-01',
    });

void main() {
  test('rent belongs to the tenant with that id, not to a namesake', () {
    final all = [_payment('1', tenantId: 't1'), _payment('2', tenantId: 't2'), _payment('3', tenantId: 't1', room: '9')];
    expect(tenantRent('t1', 'Asha', '1', all).payments.map((p) => p.id).toSet(), {'1', '3'});
  });

  test('money the tenant says is paid is not overdue', () {
    expect(payState(_payment('1', status: 'awaiting_verification')), 'review');
    expect(payState(_payment('1')), 'overdue');
  });

  testWidgets('a slow connection does not ask to sign in again', (tester) async {
    final server = _Server()..slow = Completer<void>();
    await _open(tester, server, settle: false);
    for (var i = 0; i < 9; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.byType(PhoneLoginScreen), findsNothing);
    expect(find.textContaining('Still connecting'), findsOneWidget);

    server.slow!.complete();
    await _settle(tester);
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Alpha House'), findsWidgets);
  });

  testWidgets('a server error offers to try again and keeps the session', (tester) async {
    final server = _Server()..failWith = 500;
    await _open(tester, server);
    expect(find.text('Try again'), findsOneWidget);
    server.failWith = null;
    await tester.tap(find.text('Try again'));
    await _settle(tester);
    expect(find.text('Alpha House'), findsWidgets);
  });

  testWidgets('signing out also ends the session on the server', (tester) async {
    final server = _Server();
    await _open(tester, server);
    final container = ProviderScope.containerOf(tester.element(find.byType(MaterialApp)), listen: false);
    unawaited(container.read(sessionControllerProvider.notifier).logout());
    await _settle(tester);
    expect(server.sent('POST', '/pg/auth/logout').single.headers['Authorization'], 'Bearer token');
    expect(await const FlutterSecureStorage().read(key: 'owner_auth_token'), isNull);
    expect(find.byType(PhoneLoginScreen), findsOneWidget);
  });

  testWidgets('a tapped push opens its screen in the hostel it is about', (tester) async {
    final server = _Server({
      'GET /pg/complaints/c1': {'id': 'c1', 'title': 'Tap leaks', 'description': '', 'status': 'open', 'priority': 'low', 'tenant_name': 'Asha', 'created_at': '2026-12-01T10:00:00+00:00'},
    });
    await _open(tester, server);
    PushNotificationService.handleTap({'action_route': 'admin.hostel_owner.complaint.view', 'action_id': 'c1', 'property_id': 'b'});
    await _settle(tester);
    await _settle(tester);
    expect(find.byType(ComplaintDetailScreen), findsOneWidget);
    expect(server.sent('GET', '/pg/complaints/c1').last.headers['X-Property-Id'], 'b');
  });

  testWidgets('"money still open" opens the check-out page', (tester) async {
    final server = _Server({
      'GET /pg/notifications': [
        {'id': 'n1', 'type': 'checked_out', 'title': 'Money still open', 'description': 'Open this to settle it.', 'is_read': false, 'action_route': 'admin.hostel_owner.booking.check_out', 'action_id': 's1', 'hostel_id': 'a', 'created_at': '2026-12-01T10:00:00+00:00'},
      ],
      'GET /pg/bookings/s1/settlement': {'booking_id': 's1', 'tenant_name': 'Asha Tenant', 'room_number': '101', 'status': 'completed', 'leaves_on': '2026-12-01', 'owed': 500, 'held': 0, 'still_owed': 500, 'is_open': true},
    });
    await _open(tester, server);
    await tester.tap(find.bySemanticsLabel(RegExp('^Notifications')).first);
    await _settle(tester);
    await tester.tap(find.text('Money still open').last);
    await _settle(tester);
    expect(find.byType(CheckOutScreen), findsOneWidget);
    expect(find.text('Asha Tenant · Room 101'), findsOneWidget);
    expect(find.textContaining('Open Asha'), findsOneWidget); // no deposit to settle it from
  });

  testWidgets('hostels show how many beds are filled', (tester) async {
    await _open(tester, _Server());
    await tester.tap(find.text('Alpha House').first);
    await _settle(tester);
    expect(find.textContaining('7/12 beds filled'), findsNWidgets(2));
  });

  testWidgets('a cleared bank field is sent empty', (tester) async {
    final server = _Server({
      'GET /pg/settings': {'bankAccountHolderName': 'Raj', 'bankAccountNumber': '123456789012', 'bankIfsc': 'HDFC0001234', 'bankName': 'HDFC'},
      'POST /pg/settings/bank': <String, Object?>{},
    });
    await _open(tester, server, screen: Builder(builder: (c) => TextButton(onPressed: () => hmPush(c, const BankSettingsScreen()), child: const Text('open'))));
    await tester.tap(find.text('open'));
    await _settle(tester);
    await tester.enterText(find.byType(TextFormField).at(1), '');
    await tester.tap(find.text('Save Changes'));
    await _settle(tester);
    expect((server.sent('POST', '/pg/settings/bank').single.data as Map)['bankAccountNumber'], '');
    expect(find.byType(BankSettingsScreen), findsNothing);
  });

  testWidgets('automatic rent bills are asked for before they are turned on', (tester) async {
    final server = _Server({
      'GET /pg/settings': {'automaticRentBills': false},
      'POST /pg/settings/rent-bills': {'automaticRentBills': true},
    });
    await _open(tester, server, screen: const SettingsScreen());
    await tester.tap(find.text('Automatic rent bills'));
    await _settle(tester);
    expect(server.sent('POST', '/pg/settings/rent-bills'), isEmpty);
    await tester.tap(find.text('Turn on'));
    await _settle(tester);
    expect(server.sent('POST', '/pg/settings/rent-bills').single.data, {'automatic': true});
  });

  testWidgets('a new number is confirmed with a code and gives a new token', (tester) async {
    final server = _Server({
      'POST /pg/profile/phone/request-otp': {'sent': true},
      'POST /pg/profile/phone/verify': {'phone': '+919825041873', 'token': 'new-token'},
    });
    await _open(tester, server, screen: Builder(builder: (c) => TextButton(onPressed: () => hmPush(c, const ChangePhoneScreen()), child: const Text('open'))));
    await tester.tap(find.text('open'));
    await _settle(tester);
    await tester.enterText(find.byType(TextField).first, '9825041873');
    await tester.tap(find.text('Send code'));
    await _settle(tester);
    await tester.enterText(find.byType(TextField).last, '246810');
    await tester.tap(find.text('Confirm number'));
    await _settle(tester);
    expect(server.sent('POST', '/pg/profile/phone/verify').single.data, {'phone': '+919825041873', 'otp_code': '246810', 'channel': 'whatsapp'});
    expect(await const FlutterSecureStorage().read(key: 'owner_auth_token'), 'new-token');
    expect(find.byType(ChangePhoneScreen), findsNothing);
  });

  const guard = {'id': 's1', 'full_name': 'Ravi Guard', 'first_name': 'Ravi', 'last_name': 'Guard', 'role': 'Security', 'status': 'active', 'monthly_salary': 9000, 'joined_on': '2026-01-01', 'phone': '+919825041873', 'app_access': true};

  testWidgets('app access of staff can be taken away', (tester) async {
    final server = _Server();
    await _open(tester, server, screen: Builder(builder: (c) => TextButton(onPressed: () => hmPush(c, StaffFormScreen(staff: Staff.fromJson(guard))), child: const Text('open'))));
    await tester.tap(find.text('open'));
    await _settle(tester);
    await tester.tap(find.text('Staff app access'));
    await tester.pump();
    await tester.tap(find.widgetWithText(HmButton, 'Save'));
    await _settle(tester);
    final body = server.sent('PUT', '/pg/staff/s1').single.data as Map;
    expect([body['appAccess'], body['status'], body['firstName'], body['monthlySalary']], [false, 'active', 'Ravi', 9000.0]);
  });

  testWidgets('a wrong attendance entry is corrected', (tester) async {
    final server = _Server({
      'GET /pg/staff': [guard],
      'GET /pg/attendance': [
        {'id': 'd1', 'staff_id': 's1', 'staff_name': 'Ravi Guard', 'date': '2026-12-25', 'status': 'present'},
      ],
      'GET /pg/attendance/summary': {'month': '2026-12', 'summary': <Object?>[]},
    });
    await _open(tester, server, screen: const AttendanceScreen());
    await tester.tap(find.text('Ravi Guard'));
    await _settle(tester);
    await tester.tap(find.text('Absent'));
    await _settle(tester);
    expect(server.sent('PUT', '/pg/attendance/d1').single.data, {'status': 'absent'});
    expect(server.sent('GET', '/pg/attendance').length, greaterThan(1));
  });
}
