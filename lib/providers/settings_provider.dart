import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class SettingsProvider with ChangeNotifier {
  static const _secure = FlutterSecureStorage();
  String? _apiKey;
  String _defaultCategories = AppConstants.categoryAll;
  String _defaultPurity = AppConstants.puritySFW;
  String _defaultSorting = AppConstants.sortDateAdded;
  bool _isDarkTheme = true;
  String _themeColor = 'indigo'; // Default theme color
  bool _useSystemColors = true; // Use Material You colors when available
  bool _reduceTransparency = false; // Disable glass/blur effects app-wide
  bool _isLoaded = false;

  // Getters
  String? get apiKey => _apiKey;
  String get defaultCategories => _defaultCategories;
  String get defaultPurity => _defaultPurity;
  String get defaultSorting => _defaultSorting;
  bool get isDarkTheme => _isDarkTheme;
  String get themeColor => _themeColor;
  bool get useSystemColors => _useSystemColors;
  bool get reduceTransparency => _reduceTransparency;
  bool get isLoaded => _isLoaded;
  // Glass settings
  String get glassPreset => _glassPreset;
  double get glassTintAmount => _glassTintAmount;
  String _glassPreset = 'regular';
  double _glassTintAmount = 0.35;

  // Get current theme colors
  Color get primaryColor =>
      (AppConstants.themePresets[_themeColor] ??
          AppConstants.themePresets['indigo']!)['primary']!;
  Color get accentColor =>
      (AppConstants.themePresets[_themeColor] ??
          AppConstants.themePresets['indigo']!)['accent']!;

  // Load settings from storage
  Future<void> loadSettings() async {
    if (_isLoaded) return;

    try {
      final prefs = await SharedPreferences.getInstance();

      // The key lives in the keystore; move any old plain-text copy over once.
      _apiKey = await _secure.read(key: 'apiKey');
      final legacyKey = prefs.getString('apiKey');
      if (legacyKey != null) {
        _apiKey ??= legacyKey;
        await _secure.write(key: 'apiKey', value: _apiKey);
        await prefs.remove('apiKey');
      }
      _defaultCategories =
          prefs.getString('defaultCategories') ?? AppConstants.categoryAll;
      _defaultPurity =
          prefs.getString('defaultPurity') ?? AppConstants.puritySFW;
      _defaultSorting =
          prefs.getString('defaultSorting') ?? AppConstants.sortDateAdded;
      _isDarkTheme = prefs.getBool('isDarkTheme') ?? true;
      final savedTheme = prefs.getString('themeColor') ?? 'indigo';
      _themeColor = AppConstants.themePresets.containsKey(savedTheme)
          ? savedTheme
          : 'indigo';
      _useSystemColors = prefs.getBool('useSystemColors') ?? true;
      _reduceTransparency = prefs.getBool('reduceTransparency') ?? false;
      // Glass settings
      _glassPreset = prefs.getString('glassPreset') ?? 'regular';
      _glassTintAmount = prefs.getDouble('glassTintAmount') ?? 0.35;

      if (!['regular', 'clear', 'frosted', 'smoked']
          .contains(_glassPreset)) {
        _glassPreset = 'regular';
      }

      _isLoaded = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading settings: $e');
    }
  }

  // Save API key
  Future<void> setApiKey(String? key) async {
    final trimmedKey = key?.trim();
    _apiKey = trimmedKey;
    if (trimmedKey != null && trimmedKey.isNotEmpty) {
      await _secure.write(key: 'apiKey', value: trimmedKey);
    } else {
      await _secure.delete(key: 'apiKey');
    }
    notifyListeners();
  }

  // Set default categories
  Future<void> setDefaultCategories(String categories) async {
    _defaultCategories = categories;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('defaultCategories', categories);
    notifyListeners();
  }

  // Set default purity
  Future<void> setDefaultPurity(String purity) async {
    _defaultPurity = purity;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('defaultPurity', purity);
    notifyListeners();
  }

  // Set default sorting
  Future<void> setDefaultSorting(String sorting) async {
    _defaultSorting = sorting;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('defaultSorting', sorting);
    notifyListeners();
  }

  // Toggle theme
  Future<void> toggleTheme() async {
    _isDarkTheme = !_isDarkTheme;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkTheme', _isDarkTheme);
    notifyListeners();
  }

  // Set theme color
  Future<void> setThemeColor(String color) async {
    if (AppConstants.themePresets.containsKey(color)) {
      _themeColor = color;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('themeColor', color);
      notifyListeners();
    }
  }

  // Toggle use system colors
  Future<void> toggleUseSystemColors() async {
    _useSystemColors = !_useSystemColors;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('useSystemColors', _useSystemColors);
    notifyListeners();
  }

  // Toggle reduce transparency (disables glass/blur effects app-wide)
  Future<void> toggleReduceTransparency() async {
    _reduceTransparency = !_reduceTransparency;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('reduceTransparency', _reduceTransparency);
    notifyListeners();
  }

  // Clear cache
  Future<void> clearCache() async {
    // This would clear image cache
    // Implementation depends on cache manager
    notifyListeners();
  }

  // Set glass preset
  Future<void> setGlassPreset(String preset) async {
  const allowed = ['regular', 'clear', 'frosted', 'smoked'];
  if (!allowed.contains(preset)) return;

  _glassPreset = preset;

  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('glassPreset', preset);

  notifyListeners();
  }

  Future<void> setGlassTintAmount(double amount) async {
    _glassTintAmount = amount.clamp(0.0, 1.0);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('glassTintAmount', _glassTintAmount);

    notifyListeners();
}

  // Reset to defaults
  Future<void> resetToDefaults() async {
    _apiKey = null;
    _defaultCategories = AppConstants.categoryAll;
    _defaultPurity = AppConstants.puritySFW;
    _defaultSorting = AppConstants.sortDateAdded;
    _isDarkTheme = true;
    _themeColor = 'indigo';
    _reduceTransparency = false;
    _glassPreset = 'regular';
    _glassTintAmount = 0.35;

    final prefs = await SharedPreferences.getInstance();
    await _secure.delete(key: 'apiKey');
    await prefs.remove('defaultCategories');
    await prefs.remove('defaultPurity');
    await prefs.remove('defaultSorting');
    await prefs.remove('isDarkTheme');
    await prefs.remove('themeColor');
    await prefs.remove('useSystemColors');
    await prefs.remove('reduceTransparency');
    await prefs.remove('glassPreset');
    await prefs.remove('glassTintAmount');

    notifyListeners();
  }
}
