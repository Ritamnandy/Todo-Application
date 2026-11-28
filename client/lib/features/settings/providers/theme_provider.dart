import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted UI theme preference (light / dark / system).
class ThemeProvider extends ChangeNotifier {
  ThemeProvider() {
    init();
  }

  static const _themeModeKey = 'theme_mode';

  SharedPreferences? _prefs;
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final index = _prefs!.getInt(_themeModeKey) ?? ThemeMode.light.index;
    _themeMode = ThemeMode.values[index];
    notifyListeners();
  }

  /// Persists and applies a new theme mode.
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs?.setInt(_themeModeKey, mode.index);
    notifyListeners();
  }
}
