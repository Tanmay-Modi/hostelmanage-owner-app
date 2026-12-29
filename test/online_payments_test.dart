import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostelmanage_owner/core/network/api_client.dart';
import 'package:hostelmanage_owner/core/providers/auth_providers.dart';
import 'package:hostelmanage_owner/data/models/payment.dart';
import 'package:hostelmanage_owner/features/dashboard/screens/dashboard_screen.dart';
import 'package:hostelmanage_owner/features/hostels/screens/add_hostel_screen.dart';
import 'package:hostelmanage_owner/features/payments/widgets/payment_ui.dart';
import 'package:hostelmanage_owner/features/settings/screens/online_payments_screen.dart';
import 'package:hostelmanage_owner/shared/ui/ui.dart';

const _path = '/pg/settings/online-payments';

Map<String, Object?> _state({bool enabled = false, bool connected = false, int hostels = 2}) => {
      'enabled': enabled,
      'available': true,
      'test_mode': true,
      'status': connected ? 'active' : 'not_connected',
      'status_label': connected ? 'Connected' : 'Not connected',
      'connected': connected,
      'can_check_status': false,
      'bank_last_digits': connected ? '9012' : null,
      'platform_name': 'Hostel Manage',
      'commission_percent': 2.0,
      'hostel_count': hostels,
      'only_this_hostel': false,
      'own_waiting': null,
      'business_types': [
        {'value': 'individual', 'label': 'Individual (no registered business)'},
        {'value': 'private_limited', 'label': 'Private Limited'},
      ],
      'suggested': {'holder': 'Raj Patel', 'ifsc': 'HDFC0000317', 'saved_digits': '9012', 'gstin': '', 'legal_name': 'Raj Patel', 'contact_name': 'Raj Patel', 'email': 'raj@example.test', 'phone': '9300000001'},
    };

class _Server implements HttpClientAdapter {
  _Server(this.online);

  Map<String, Object?> online;
  Map<String, Object?>? refuse;
  final requests = <RequestOptions>[];

  Iterable<RequestOptions> sent(String path) => requests.where((r) => r.method == 'POST' && r.path == path);

  (int, Map<String, Object?>) _answer(RequestOptions o) {
    if (o.method == 'POST' && refuse != null) return (422, {'success': false, 'message': 'Please check the marked fields.', 'errors': refuse});
    Object? data = const [];
    switch (o.path) {
      case '$_path/switch':
        online = {...online, 'enabled': (o.data as Map)['enabled']};
        data = online;
      case '$_path/connect':
        final own = (o.data as Map)['only_this_hostel'] == true;
        data = online = {..._state(enabled: true, connected: true), if (own) 'own_waiting': {'status_label': 'Being checked by Razorpay', 'status_note': null}};
      case '$_path/use-main':
        data = online = _state(enabled: true, connected: true);
      case _path:
        data = online;
      case '/pg/auth/register/categories':
        data = [{'id': 'cat', 'name': 'Boys', 'slug': 'boys'}];
      case '/pg/tenants/property/a':
        data = [{'id': 't1', 'first_name': 'Asha', 'last_name': 'Patel', 'name': 'Asha Patel', 'full_name': 'Asha Patel', 'phone': '9300000002', 'email': 'asha@example.test'}];
      case '/pg/properties':
        data = o.method == 'POST'
            ? {'id': 'c', 'name': 'x'}
            : [{'id': 'a', 'name': 'Alpha', 'city': 'Surat', 'state': 'Gujarat', 'status': 'active', 'total_rooms': 1, 'available_rooms': 1, 'is_current': true}];
    }
    return (200, {'success': true, 'data': data});
  }

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    final (status, body) = _answer(options);
    return ResponseBody.fromString(jsonEncode(body), status, headers: {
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

Future<void> _open(WidgetTester tester, _Server server, Widget screen) async {
  FlutterSecureStorage.setMockInitialValues({
    'owner_auth_token': 'token',
    'owner_session_json': jsonEncode({'id': 'o1', 'name': 'Raj Patel', 'roles': ['ROLE_PG_OWNER']}),
  });
  tester.view.physicalSize = const Size(800, 3600); // the test font is very wide
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [apiClientProvider.overrideWithValue(ApiClient(tokenProvider: () async => 'token')..httpClientAdapter = server)],
    child: MaterialApp(theme: ThemeData.light(), home: HmTabBarScope(child: screen)),
  ));
  await _settle(tester);
}

Finder _field(String label) => find.descendant(of: find.byWidgetPredicate((w) => w is HmField && w.label == label), matching: find.byType(TextField));

void main() {
  testWidgets('the owner switches it on and connects the bank account', (tester) async {
    final server = _Server(_state());
    await _open(tester, server, const OnlinePaymentsScreen());
    await tester.tap(find.byType(HmToggle));
    await _settle(tester);
    expect(server.sent('$_path/switch').single.data, {'enabled': true});

    final connect = find.widgetWithText(HmButton, 'Connect bank account');
    await tester.tap(connect);
    await _settle(tester);
    expect(find.textContaining('personal PAN of the owner'), findsOneWidget);
    expect(server.sent('$_path/connect'), isEmpty);

    await tester.enterText(_field("Owner's PAN"), 'abcpe1234f');
    await tester.tap(find.byType(HmCheckRow));
    await _settle(tester);
    await tester.tap(connect);
    await _settle(tester);
    expect(server.sent('$_path/connect').single.data, {
      'holder': 'Raj Patel', 'ifsc': 'HDFC0000317', 'legal_name': 'Raj Patel', 'contact_name': 'Raj Patel', 'email': 'raj@example.test', 'phone': '9300000001', 'pan': 'ABCPE1234F', 'business_type': 'individual', 'agree': true,
    });
    expect(find.text('9012'), findsOneWidget);
    expect(find.text('All your hostels'), findsOneWidget);
    expect(connect, findsNothing);
  });

  testWidgets('what the server refuses is shown', (tester) async {
    final server = _Server(_state())..refuse = {'email': ['Enter a valid email address.']};
    await _open(tester, server, const OnlinePaymentsScreen());
    await tester.enterText(_field("Owner's PAN"), 'ABCPE1234F');
    await tester.tap(find.byType(HmCheckRow));
    await _settle(tester);
    await tester.tap(find.widgetWithText(HmButton, 'Connect bank account'));
    await _settle(tester);
    expect(find.text('Enter a valid email address.'), findsOneWidget);
  });

  testWidgets('one hostel can use another bank account, and go back', (tester) async {
    final server = _Server(_state(enabled: true, connected: true));
    await _open(tester, server, const OnlinePaymentsScreen());
    expect(find.text('Connect bank account'), findsNothing);
    await tester.tap(find.text('Use another account for this hostel'));
    await _settle(tester);
    for (final (label, text) in [('Account number', '123456789012'), ('Account number again', '123456789013'), ("Owner's PAN", 'ABCPE1234F')]) {
      await tester.enterText(_field(label), text);
    }
    await tester.tap(find.byType(HmCheckRow));
    await _settle(tester);
    final connect = find.widgetWithText(HmButton, 'Connect bank account');
    await tester.tap(connect);
    await _settle(tester);
    expect(find.text('The two account numbers are not the same'), findsOneWidget);
    await tester.enterText(_field('Account number again'), '123456789012');
    await tester.tap(connect);
    await _settle(tester);
    expect(find.text('Enter a valid email address'), findsOneWidget, reason: 'the email of the main account is not offered');
    await tester.enterText(_field('Email'), 'second@example.test');
    await tester.tap(connect);
    await _settle(tester);
    final sent = server.sent('$_path/connect').single.data as Map;
    expect([sent['only_this_hostel'], sent['account'], sent['email']], [true, '123456789012', 'second@example.test']);
    expect(find.text('Being checked by Razorpay'), findsOneWidget);
    expect(connect, findsNothing);

    await tester.tap(find.text('Use my main account for this hostel'));
    await _settle(tester);
    expect(server.sent('$_path/use-main'), hasLength(1));
    expect(find.text('Being checked by Razorpay'), findsNothing);
  });

  testWidgets('with one hostel there is no choice of accounts', (tester) async {
    await _open(tester, _Server(_state(enabled: true, connected: true, hostels: 1)), const OnlinePaymentsScreen());
    expect(find.text('Use another account for this hostel'), findsNothing);
  });

  testWidgets('a hostel is added without any payment details', (tester) async {
    final server = _Server(_state());
    await _open(tester, server, const AddHostelScreen());
    // The app has loaded the session long before.
    ProviderScope.containerOf(tester.element(find.byType(AddHostelScreen))).listen(sessionControllerProvider, (_, _) {});
    await _settle(tester);
    expect(find.byType(HmToggle), findsNothing);
    for (final (label, text) in [('Hostel name', 'Gamma House'), ('City', 'Surat'), ('State', 'Gujarat'), ('Pincode', '395001'), ('Full address', '1 New Road')]) {
      await tester.enterText(_field(label), text);
    }
    await tester.tap(find.widgetWithText(HmButton, 'Add hostel'));
    await _settle(tester);
    final request = server.sent('/pg/properties').single;
    expect((request.data as Map).containsKey('payout'), isFalse);
    expect(request.headers['Idempotency-Key'], hasLength(32));
  });

  testWidgets('Home asks to set it up, and then shows the money of this month', (tester) async {
    final server = _Server({..._state(), 'invite': true});
    await _open(tester, server, const DashboardScreen());
    expect(find.text('Let tenants pay online'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await _settle(tester);

    final month = {'test_mode': false, 'count': 2, 'paid': 14500, 'deductions': 400.5, 'owner_share': 14099.5, 'waiting': 6000};
    await _open(tester, _Server({..._state(enabled: true, connected: true), 'invite': false, 'this_month': month}), const DashboardScreen());
    expect(find.text('₹14,500'), findsOneWidget);
    expect(find.textContaining('₹6,000 not sent yet'), findsOneWidget);
    expect(find.text('Let tenants pay online'), findsNothing);
    expect(find.text('Test mode, no real money'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await _settle(tester);
  });

  testWidgets('a bill paid online shows what the hostel gets', (tester) async {
    final bill = Payment.fromJson({
      'id': 'p1', 'tenant_name': 'Asha', 'room_number': '101', 'amount': 8000, 'received_amount': 8000, 'due_date': '2026-12-05', 'paid_at': '2026-12-04', 'status': 'paid', 'status_label': 'Paid', 'payment_method': 'razorpay', 'billing_period': '2026-12',
      'online_payments': [
        {'amount': 8000, 'test_mode': false, 'fees': 211.31, 'commission': 160, 'owner_share': 7628.69, 'status_label': 'Sent to the hostel'},
      ],
    });
    await _open(tester, _Server(_state()), PaymentDetailScreen(payment: bill));
    expect(find.text('You get'), findsOneWidget);
    expect(find.text('₹7,628.69'), findsOneWidget);
    expect(find.text('Sent to the hostel'), findsOneWidget);
    expect(find.text('Paid online'), findsWidgets);
    expect(find.text('Undo payment'), findsNothing);
  });
}
