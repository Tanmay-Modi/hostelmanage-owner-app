import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostelmanage_owner/core/providers/data_providers.dart';
import 'package:hostelmanage_owner/core/theme/app_theme.dart';
import 'package:hostelmanage_owner/data/models/gallery_image.dart';
import 'package:hostelmanage_owner/data/models/subscription_status.dart';
import 'package:hostelmanage_owner/features/gallery/screens/gallery_screen.dart';
import 'package:hostelmanage_owner/features/subscription/screens/subscription_screen.dart';
import 'package:hostelmanage_owner/shared/ui/hm_scaffold.dart';

/// Gallery and Subscription lay out without overflow on narrow and wide
/// phones, in light and dark, with data and empty. Set SHOTS=1 to also write
/// PNGs to build/layout_shots/ for a visual check.
final _images = [
  for (var i = 0; i < 5; i++) GalleryImage(id: 'g$i', imageUrl: '', isCover: i == 0, sortOrder: i, caption: i == 1 ? 'Double room, 2nd floor' : null),
];
final _status = SubscriptionStatus.fromJson({
  'subscription': {'plan': 'standard', 'plan_name': 'Standard', 'price_rupees': 2499, 'billing_period': 'monthly', 'status': 'active', 'start_at': '2026-12-01', 'end_at': '2026-12-31', 'next_charge_at': '2027-01-01'},
  'payments': [
    {'id': 'p1', 'amount': 2499, 'status': 'paid', 'paid_at': '2026-12-01 10:12'},
    {'id': 'p2', 'amount': 2499, 'status': 'failed', 'paid_at': null},
  ],
});

Future<void> _loadFonts() async {
  final bytes = File('assets/fonts/Nunito-Variable.ttf').readAsBytesSync();
  final loader = FontLoader('Nunito')..addFont(Future.value(ByteData.view(bytes.buffer)));
  await loader.load();
}

Future<void> _check(WidgetTester tester, Widget screen, String name, {required double width, required bool dark, required bool empty}) async {
  tester.view.physicalSize = Size(width * 2, 900 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      galleryImagesProvider.overrideWith((ref) async => empty ? <GalleryImage>[] : _images),
      subscriptionStatusProvider.overrideWith((ref) async => empty ? const SubscriptionStatus(payments: []) : _status),
    ],
    child: RepaintBoundary(
      key: key,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        home: HmTabBarScope(child: screen),
      ),
    ),
  ));
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 400));
  }
  expect(tester.takeException(), isNull, reason: '$name overflowed or threw');
  if (Platform.environment['SHOTS'] == '1') {
    await tester.runAsync(() async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      Directory('build/layout_shots').createSync(recursive: true);
      File('build/layout_shots/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }
}

void main() {
  setUpAll(_loadFonts);
  for (final width in [320.0, 430.0]) {
    for (final dark in [false, true]) {
      for (final empty in [false, true]) {
        final tag = '${width.toInt()}_${dark ? 'dark' : 'light'}${empty ? '_empty' : ''}';
        testWidgets('gallery $tag', (t) => _check(t, const GalleryScreen(), 'gallery_$tag', width: width, dark: dark, empty: empty));
        testWidgets('subscription $tag', (t) => _check(t, const SubscriptionScreen(), 'subscription_$tag', width: width, dark: dark, empty: empty));
      }
    }
  }
}
