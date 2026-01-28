import 'package:shared_preferences/shared_preferences.dart';

class TrackedCoinsService {
  static const String _key = 'tracked_coins';
  static const List<String> _defaultCoins = ['BTC', 'ETH'];

  final SharedPreferences _prefs;

  TrackedCoinsService(this._prefs);

  /// Get list of tracked coin symbols
  Future<List<String>> getTrackedCoins() async {
    final List<String>? tracked = _prefs.getStringList(_key);
    if (tracked == null || tracked.isEmpty) {
      // First time - set defaults
      await _prefs.setStringList(_key, _defaultCoins);
      return List.from(_defaultCoins);
    }
    return tracked;
  }

  /// Add a coin to tracked list
  Future<bool> addTrackedCoin(String symbol) async {
    final tracked = await getTrackedCoins();
    if (!tracked.contains(symbol)) {
      tracked.add(symbol);
      return await _prefs.setStringList(_key, tracked);
    }
    return true; // Already tracked
  }

  /// Remove a coin from tracked list
  Future<bool> removeTrackedCoin(String symbol) async {
    final tracked = await getTrackedCoins();
    if (tracked.contains(symbol)) {
      tracked.remove(symbol);
      return await _prefs.setStringList(_key, tracked);
    }
    return true; // Already not tracked
  }

  /// Check if a coin is tracked
  Future<bool> isTracked(String symbol) async {
    final tracked = await getTrackedCoins();
    return tracked.contains(symbol);
  }

  /// Toggle tracked status
  Future<bool> toggleTrackedCoin(String symbol) async {
    if (await isTracked(symbol)) {
      return await removeTrackedCoin(symbol);
    } else {
      return await addTrackedCoin(symbol);
    }
  }
}
