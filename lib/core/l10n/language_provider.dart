import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'l10n.dart';

/// The language of the app: the saved choice, or the language of the phone
/// until somebody chooses one. Kept after signing out.
class LanguageController extends StateNotifier<AppLanguage> {
  LanguageController() : super(AppLanguage.fromCode(PlatformDispatcher.instance.locale.languageCode)) {
    L10n.current = state;
    _load();
  }

  static const _key = 'pref_language';
  final _storage = const FlutterSecureStorage();
  bool _chosen = false;

  Future<void> _load() async {
    try {
      final saved = await _storage.read(key: _key);
      if (saved != null && !_chosen && mounted) _set(AppLanguage.fromCode(saved));
    } catch (_) {
      // Storage unavailable (e.g. tests): keep the language of the phone.
    }
  }

  void _set(AppLanguage language) {
    L10n.current = language;
    state = language;
  }

  Future<void> select(AppLanguage language) async {
    _chosen = true;
    _set(language);
    try {
      await _storage.write(key: _key, value: language.code);
    } catch (_) {}
  }
}

final languageProvider = StateNotifierProvider<LanguageController, AppLanguage>((ref) => LanguageController());
