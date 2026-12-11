import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase init (push notifications) is deliberately deferred until the
  // Android/iOS apps are registered under the hostelmanage-16923 project and
  // google-services.json/GoogleService-Info.plist are added — see README.

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const ProviderScope(child: HostelManageOwnerApp()));
}
