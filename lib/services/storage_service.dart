import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_state.dart';

class StorageService {
  static const String _key = 'stan_time_state_v1';

  Future<AppState> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return AppState();
    try {
      return AppState.fromExportText(raw);
    } catch (_) {
      return AppState();
    }
  }

  Future<void> save(AppState state) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, state.toExportText());
  }
}
