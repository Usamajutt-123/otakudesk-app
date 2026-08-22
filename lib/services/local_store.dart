import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../models/library_item.dart';

/// Thin wrapper over shared_preferences for all local, on-device state:
/// favorites, history, theme mode, and the API base URL override.
class LocalStore {
  LocalStore._(this._prefs);

  final SharedPreferences _prefs;
  static LocalStore? _instance;

  static Future<LocalStore> init() async {
    if (_instance != null) return _instance!;
    final prefs = await SharedPreferences.getInstance();
    _instance = LocalStore._(prefs);
    return _instance!;
  }

  static LocalStore get instance {
    assert(_instance != null, 'LocalStore.init() must be called before use');
    return _instance!;
  }

  // ----- API base URL -----
  String get apiBaseUrl {
    final override = _prefs.getString(AppConfig.apiBaseUrlPrefKey);
    return (override == null || override.trim().isEmpty) ? AppConfig.defaultApiBaseUrl : override.trim();
  }

  Future<void> setApiBaseUrl(String value) =>
      _prefs.setString(AppConfig.apiBaseUrlPrefKey, value.trim());

  // ----- Theme -----
  /// 'dark' | 'light' | 'system'
  String get themeMode => _prefs.getString(AppConfig.themeModePrefKey) ?? 'system';

  Future<void> setThemeMode(String value) => _prefs.setString(AppConfig.themeModePrefKey, value);

  // ----- Favorites -----
  List<LibraryItem> getFavorites() => _readList(AppConfig.favoritesPrefKey);

  Future<void> setFavorites(List<LibraryItem> items) =>
      _prefs.setString(AppConfig.favoritesPrefKey, jsonEncode(items.map((e) => e.toJson()).toList()));

  // ----- History -----
  List<LibraryItem> getHistory() => _readList(AppConfig.historyPrefKey);

  Future<void> setHistory(List<LibraryItem> items) =>
      _prefs.setString(AppConfig.historyPrefKey, jsonEncode(items.map((e) => e.toJson()).toList()));

  List<LibraryItem> _readList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => LibraryItem.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (_) {}
    return [];
  }
}
