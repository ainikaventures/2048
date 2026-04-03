import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const _themeKey = 'theme_mode';
  static const _bgKey = 'background_index';
  static const _tileImagePrefix = 'tile_image_';

  static const tileValues = [2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048];

  late SharedPreferences _prefs;
  ThemeMode _themeMode = ThemeMode.system;
  int _backgroundIndex = 0;
  final Map<int, String> _tileImagePaths = {};

  ThemeMode get themeMode => _themeMode;
  int get backgroundIndex => _backgroundIndex;
  Map<int, String> get tileImagePaths => Map.unmodifiable(_tileImagePaths);

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final themeStr = _prefs.getString(_themeKey) ?? 'system';
    _themeMode = _themeModeFromString(themeStr);
    _backgroundIndex = _prefs.getInt(_bgKey) ?? 0;
    for (final v in tileValues) {
      final path = _prefs.getString('$_tileImagePrefix$v');
      if (path != null && File(path).existsSync()) {
        _tileImagePaths[v] = path;
      }
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs.setString(_themeKey, _themeModeToString(mode));
    notifyListeners();
  }

  Future<void> setBackgroundIndex(int index) async {
    _backgroundIndex = index;
    await _prefs.setInt(_bgKey, index);
    notifyListeners();
  }

  Future<bool> pickTileImage(int value) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );
    if (picked == null) return false;

    final dir = await getApplicationDocumentsDirectory();
    final dest = p.join(dir.path, 'tile_$value.jpg');
    await File(picked.path).copy(dest);

    _tileImagePaths[value] = dest;
    await _prefs.setString('$_tileImagePrefix$value', dest);
    notifyListeners();
    return true;
  }

  Future<void> removeTileImage(int value) async {
    final path = _tileImagePaths.remove(value);
    await _prefs.remove('$_tileImagePrefix$value');
    if (path != null) {
      final f = File(path);
      if (f.existsSync()) await f.delete();
    }
    notifyListeners();
  }

  Future<void> resetAll() async {
    _themeMode = ThemeMode.system;
    _backgroundIndex = 0;
    for (final v in List.of(_tileImagePaths.keys)) {
      await removeTileImage(v);
    }
    await _prefs.remove(_themeKey);
    await _prefs.remove(_bgKey);
    notifyListeners();
  }

  static ThemeMode _themeModeFromString(String s) {
    switch (s) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String _themeModeToString(ThemeMode m) {
    switch (m) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      default:
        return 'system';
    }
  }
}
