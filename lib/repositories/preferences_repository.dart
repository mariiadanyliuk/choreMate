import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/utils/environment.dart';

/// Thin wrapper around [SharedPreferences] used for small local settings
/// (interface language, task filters/sorting and the cached task list).
///
/// All calls are defensive: when the platform plugin is unavailable (for
/// example in widget tests) the repository simply behaves as an in-memory
/// no-op instead of breaking the screen.
class PreferencesRepository {
  static const String _languageKey = 'profile_english';
  static const String _taskFilterKey = 'tasks_filter';
  static const String _taskSortKey = 'tasks_sort';
  static const String _taskViewKey = 'tasks_view';
  static const String _tasksCacheKey = 'tasks_cache';
  static const String _categoriesConfigKey = 'categories_config';

  final Map<String, Object> _fallback = <String, Object>{};

  Future<SharedPreferences?> _prefs() async {
    if (isFlutterTest) return null;
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  Future<String?> getString(String key) async {
    final SharedPreferences? prefs = await _prefs();
    if (prefs != null) return prefs.getString(key);
    return _fallback[key] as String?;
  }

  Future<void> setString(String key, String value) async {
    _fallback[key] = value;
    final SharedPreferences? prefs = await _prefs();
    await prefs?.setString(key, value);
  }

  Future<bool> getBool(String key, {bool defaultValue = false}) async {
    final SharedPreferences? prefs = await _prefs();
    if (prefs != null) return prefs.getBool(key) ?? defaultValue;
    return _fallback[key] as bool? ?? defaultValue;
  }

  Future<void> setBool(String key, bool value) async {
    _fallback[key] = value;
    final SharedPreferences? prefs = await _prefs();
    await prefs?.setBool(key, value);
  }

  Future<bool> getEnglish() => getBool(_languageKey);

  Future<void> setEnglish(bool value) => setBool(_languageKey, value);

  Future<String?> getTaskFilter() => getString(_taskFilterKey);

  Future<void> setTaskFilter(String value) => setString(_taskFilterKey, value);

  Future<String?> getTaskSort() => getString(_taskSortKey);

  Future<void> setTaskSort(String value) => setString(_taskSortKey, value);

  Future<String?> getTaskView() => getString(_taskViewKey);

  Future<void> setTaskView(String value) => setString(_taskViewKey, value);

  /// Cached task JSON so the list is available between launches even before
  /// Firestore answers.
  Future<List<Map<String, dynamic>>?> getTasksCache() async {
    final String? raw = await getString(_tasksCacheKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      return decoded
          .whereType<Map>()
          .map((Map item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveTasksCache(List<Map<String, dynamic>> tasks) async {
    await setString(_tasksCacheKey, jsonEncode(tasks));
  }

  /// Category customisation (custom zones, renamed zones, hidden zones).
  ///
  /// Kept as an opaque JSON map so the repository stays independent from the
  /// Flutter task/category models; the categories screen owns the schema.
  Future<Map<String, dynamic>?> getCategoriesConfig() async {
    final String? raw = await getString(_categoriesConfigKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {
      // Corrupted config — fall back to the default categories.
    }
    return null;
  }

  Future<void> saveCategoriesConfig(Map<String, dynamic> config) async {
    await setString(_categoriesConfigKey, jsonEncode(config));
  }
}
