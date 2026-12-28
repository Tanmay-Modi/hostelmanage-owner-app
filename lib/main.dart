import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/services/push_notification_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const ProviderScope(child: HostelManageOwnerApp()));

  // After the first screen, so the permission question and a slow network
  // never hold up the start of the app. Without the Firebase config files the
  // app works normally, just without push.
  WidgetsBinding.instance.addPostFrameCallback((_) => PushNotificationService.initialize());
}
