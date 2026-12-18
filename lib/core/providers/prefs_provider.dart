import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// UI-only preferences from the prototype's Settings screen (`App.prefs`):
/// theme and reduce-motion. Stored under their own keys so logout (which
/// clears only the auth token + owner json) keeps them.
@immutable
class UiPrefs {
  const UiPrefs({this.dark = false, this.reduceMotion = false});
  final bool dark;
  final bool reduceMotion;
  UiPrefs copyWith({bool? dark, bool? reduceMotion}) => UiPrefs(dark: dark ?? this.dark, reduceMotion: reduceMotion ?? this.reduceMotion);
}

class UiPrefsController extends StateNotifier<UiPrefs> {
  UiPrefsController() : super(const UiPrefs()) {
    _load();
  }

  static const _themeKey = 'pref_theme';
  static const _reduceKey = 'pref_reduce_motion';
  final _storage = const FlutterSecureStorage();

  Future<void> _load() async {
    try {
      final t = await _storage.read(key: _themeKey);
      final r = await _storage.read(key: _reduceKey);
      state = UiPrefs(dark: t == 'dark', reduceMotion: r == '1');
    } catch (_) {
      // Storage unavailable (e.g. tests) — keep defaults (light, motion on).
    }
  }

  Future<void> setDark(bool v) async {
    state = state.copyWith(dark: v);
    try {
      await _storage.write(key: _themeKey, value: v ? 'dark' : 'light');
    } catch (_) {}
  }

  Future<void> setReduceMotion(bool v) async {
    state = state.copyWith(reduceMotion: v);
    try {
      await _storage.write(key: _reduceKey, value: v ? '1' : '0');
    } catch (_) {}
  }
}

final uiPrefsProvider = StateNotifierProvider<UiPrefsController, UiPrefs>((ref) => UiPrefsController());

/// The hostel the owner is working in (prototype `A.propSwitch`), kept
/// across restarts. `null` until loaded or when nothing was chosen yet;
/// [selectedPropertyProvider] then falls back to the oldest property.
class SelectedPropertyController extends StateNotifier<String?> {
  SelectedPropertyController() : super(null) {
    loaded = _load();
  }

  static const _key = 'pref_property_id';
  final _storage = const FlutterSecureStorage();
  late final Future<void> loaded;

  Future<void> _load() async {
    try {
      state = await _storage.read(key: _key);
    } catch (_) {
      // Storage unavailable (e.g. tests) — no saved choice.
    }
  }

  Future<void> select(String id) async {
    state = id;
    try {
      await _storage.write(key: _key, value: id);
    } catch (_) {}
  }
}

final selectedPropertyIdPrefProvider =
    StateNotifierProvider<SelectedPropertyController, String?>((ref) => SelectedPropertyController());
