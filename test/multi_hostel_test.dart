import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostelmanage_owner/app/app.dart';
import 'package:hostelmanage_owner/core/network/api_client.dart';
import 'package:hostelmanage_owner/core/providers/data_providers.dart';
import 'package:hostelmanage_owner/core/providers/auth_providers.dart';
import 'package:hostelmanage_owner/data/models/room.dart';
import 'package:hostelmanage_owner/features/rooms/screens/room_detail_screen.dart';
import 'package:hostelmanage_owner/features/subscription/screens/subscription_blocked_screen.dart';
import 'package:hostelmanage_owner/features/tenants/screens/add_edit_tenant_screen.dart';
import 'package:hostelmanage_owner/shared/ui/ui.dart';

/// A pretend server with two hostels, one room and bed in each.
class _Server implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  final hostels = [
    {'id': 'a', 'name': 'Alpha House', 'city': 'Surat', 'state': 'Gujarat', 'status': 'active', 'total_rooms': 1, 'available_rooms': 1, 'is_current': true, 'blocked_reason': null},
    {'id': 'b', 'name': 'Beta House', 'city': 'Pune', 'state': 'Maharashtra', 'status': 'active', 'total_rooms': 1, 'available_rooms': 1, 'is_current': false, 'blocked_reason': null},
  ];

  void block(String id) => hostels.firstWhere((h) => h['id'] == id).addAll({'blocked_reason': 'TRIAL_EXPIRED', 'blocked_message': 'Your free trial has expired.'});

  Iterable<RequestOptions> sent(String method, String path) => requests.where((r) => r.method == method && r.path == path);

  (int, Object?) _answer(RequestOptions o) {
    final hostel = o.headers['X-Property-Id'];
    final room = {'id': 'r$hostel', 'room_number': '${hostel}101', 'type': 'double', 'capacity': 2, 'monthly_rent': 5000, 'status': 'available', 'property_id': hostel, 'floor': 1};
    final bed = {'id': 'bed$hostel', 'bed_code': 'B1', 'room_id': 'r$hostel', 'room_number': '${hostel}101', 'status': 'available', 'monthly_rent': 5000};
    Map<String, Object?> tenant(String id, String name, bool canAssign) =>
        {'id': id, 'name': name, 'email': '$id@example.test', 'is_active': true, 'has_booking': false, 'can_assign_bed': canAssign, 'stay_status': 'unassigned', 'created_at': '2026-06-10'};
    if (o.path == '/pg/properties' && o.method == 'POST') {
      hostels.add({...hostels.first, 'id': 'c', 'name': (o.data as Map)['name'], 'is_current': false, 'total_rooms': 0, 'available_rooms': 0});
      return (201, {'id': 'c', 'name': (o.data as Map)['name']});
    }
    return switch (o.path) {
      '/pg/properties' => (200, hostels),
      '/pg/auth/register/categories' => (200, [{'id': 'cat', 'name': 'Boys', 'slug': 'boys'}]),
      '/pg/rooms/property/a' || '/pg/rooms/property/b' => (200, [room]),
      '/pg/rooms/ra' || '/pg/rooms/rb' => (200, room),
      '/pg/beds/property/a' || '/pg/beds/property/b' => (200, [bed]),
      '/pg/tenants/property/a' || '/pg/tenants/property/b' => (200, [tenant('t1', 'Nisha of $hostel', true), tenant('t2', 'Moved Away', false)]),
      '/pg/tenants' when o.method == 'POST' => (201, tenant('t9', 'New Tenant', false)),
      _ => (200, const []),
    };
  }

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    final (status, data) = _answer(options);
    return ResponseBody.fromString(jsonEncode({'success': true, 'data': data}), status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

Future<ProviderContainer> _open(WidgetTester tester, _Server server, {Widget? screen, String? saved}) async {
  FlutterSecureStorage.setMockInitialValues({
    'owner_auth_token': 'token',
    'owner_session_json': jsonEncode({'id': 'o1', 'name': 'Raj Patel', 'roles': ['ROLE_PG_OWNER']}),
    if (saved != null) 'pref_property_id': saved,
  });
  tester.view.physicalSize = Size(screen == null ? 400 : 700, 2000); // the test font is very wide
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final client = ApiClient(tokenProvider: () async => 'token')..httpClientAdapter = server;
  await tester.pumpWidget(ProviderScope(
    overrides: [apiClientProvider.overrideWithValue(client)],
    child: screen == null ? const HostelManageOwnerApp() : MaterialApp(theme: ThemeData.light(), home: HmTabBarScope(child: screen)),
  ));
  await _settle(tester);
  return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)), listen: false);
}

/// The app has endless animations, so pumpAndSettle never returns.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 14; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  testWidgets('switching hostel reloads everything for the new hostel and is remembered', (tester) async {
    final server = _Server();
    final container = await _open(tester, server);

    expect(find.text('Alpha House'), findsWidgets);
    expect(server.requests.where((r) => r.path != '/pg/properties').map((r) => r.headers['X-Property-Id']).toSet(), {'a'});

    server.requests.clear();
    await tester.tap(find.text('Alpha House').first);
    await _settle(tester);
    await tester.tap(find.text('Beta House'));
    await _settle(tester);

    expect(find.text('Beta House'), findsWidgets);
    expect(find.text('Alpha House'), findsNothing);
    expect(server.requests, isNotEmpty);
    expect(server.requests.where((r) => r.path != '/pg/properties').map((r) => r.headers['X-Property-Id']).toSet(), {'b'});
    expect((await container.read(roomsProvider.future)).map((Room r) => r.roomNumber), ['b101']);
    expect(await const FlutterSecureStorage().read(key: 'pref_property_id'), 'b');
  });

  testWidgets('the saved hostel opens first; one that is gone is ignored', (tester) async {
    await _open(tester, _Server(), saved: 'b');
    expect(find.text('Beta House'), findsWidgets);

    await tester.pumpWidget(const SizedBox());
    final server = _Server();
    await _open(tester, server, saved: 'someone-elses');
    expect(find.text('Alpha House'), findsWidgets);
    expect(server.requests.map((r) => r.headers['X-Property-Id']), isNot(contains('someone-elses')));
  });

  testWidgets('a lapsed hostel shows the renewal page and lets the owner open another', (tester) async {
    final server = _Server()..block('a');
    await _open(tester, server);
    expect(find.byType(SubscriptionBlockedScreen), findsOneWidget);
    expect(find.text('Your free trial has expired.'), findsOneWidget);

    await tester.tap(find.text('Open another hostel'));
    await _settle(tester);
    await tester.tap(find.text('Beta House'));
    await _settle(tester);
    expect(find.byType(SubscriptionBlockedScreen), findsNothing);
    expect(find.text('Beta House'), findsWidgets);
  });

  testWidgets('a hostel can be added and opens straight away', (tester) async {
    final server = _Server();
    await _open(tester, server);
    await tester.tap(find.text('Alpha House').first);
    await _settle(tester);
    await tester.tap(find.text('Add hostel'));
    await _settle(tester);

    final fields = find.byType(TextField);
    for (final (i, text) in ['Gamma House', 'Surat', 'Gujarat', '395001', '1 New Road'].indexed) {
      await tester.enterText(fields.at(i), text);
    }
    await tester.tap(find.widgetWithText(HmButton, 'Add hostel').last);
    await _settle(tester);

    final body = server.sent('POST', '/pg/properties').single.data as Map;
    expect(body, {'name': 'Gamma House', 'categoryId': 'cat', 'address': '1 New Road', 'city': 'Surat', 'state': 'Gujarat', 'pincode': '395001'});
    expect(find.textContaining('Gamma House'), findsWidgets);
    expect(server.requests.last.headers['X-Property-Id'], 'c');
  });

  testWidgets('a free bed offers both ways to fill it', (tester) async {
    final server = _Server();
    await _open(tester, server, screen: const RoomDetailScreen(roomId: 'ra'));
    await tester.tap(find.text('Available'));
    await _settle(tester);
    expect(find.text('Add new tenant'), findsOneWidget);

    await tester.tap(find.text('Assign existing tenant'));
    await _settle(tester);
    expect(find.text('Moved Away'), findsNothing); // already has a bed elsewhere
    await tester.tap(find.text('Nisha of a'));
    await _settle(tester);
    expect(server.sent('POST', '/pg/beds/beda/assign').single.data, {'tenant_id': 't1'});
  });

  testWidgets('a new tenant added from a bed is saved with that room and bed', (tester) async {
    final server = _Server();
    await _open(tester, server, screen: const RoomDetailScreen(roomId: 'ra'));
    await tester.tap(find.text('Available'));
    await _settle(tester);
    await tester.tap(find.text('Add new tenant'));
    await _settle(tester);
    expect(find.byType(AddEditTenantScreen), findsOneWidget);
    expect(find.textContaining('Password'), findsNothing);
    expect(find.textContaining('Room a101 · B1'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'New');
    await tester.enterText(find.byType(TextField).at(1), 'Tenant');
    await tester.enterText(find.byType(TextField).at(3), 'new@example.test');
    server.requests.clear();
    await tester.tap(find.widgetWithText(HmButton, 'Add tenant'));
    await _settle(tester);

    final body = server.sent('POST', '/pg/tenants').single.data as Map;
    expect([body['propertyId'], body['roomId'], body['bedId']], ['a', 'ra', 'beda']);
    expect(server.sent('POST', '/pg/beds/beda/assign'), isEmpty);
    expect(server.sent('GET', '/pg/beds/property/a'), isNotEmpty); // room plan refreshed
    expect(find.byType(AddEditTenantScreen), findsNothing);
  });
}
