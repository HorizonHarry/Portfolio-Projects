import 'package:flutter/material.dart';
import '../../domain/entities/market_data.dart';
import '../../domain/usecases/get_market_data.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/services/tracked_coins_service.dart';

class MarketProvider with ChangeNotifier {
  final GetMarketData getMarketData;
  final TrackedCoinsService trackedCoinsService;

  List<String> _trackedCoins = [];
  List<String> get trackedCoins => _trackedCoins;

  double _alertThreshold = 2.0;
  double get alertThreshold => _alertThreshold;

  void setAlertThreshold(double value) {
    _alertThreshold = value;
    notifyListeners();
  }

  bool _isUSD = false;
  bool get isUSD => _isUSD;

  void toggleCurrency() {
    _isUSD = !_isUSD;
    notifyListeners();
  }

  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  final Map<String, DateTime> _lastAlertTime = {};
  static const Duration _alertCooldown = Duration(minutes: 5);

  MarketData? marketData;
  bool isLoading = false;
  String? errorMessage;

  MarketProvider({
    required this.getMarketData,
    required this.trackedCoinsService,
  }) {
    _loadTrackedCoins();
  }

  Future<void> _loadTrackedCoins() async {
    _trackedCoins = await trackedCoinsService.getTrackedCoins();
    notifyListeners();
  }

  Future<void> toggleTrackedCoin(String symbol) async {
    await trackedCoinsService.toggleTrackedCoin(symbol);
    _trackedCoins = await trackedCoinsService.getTrackedCoins();
    notifyListeners();
  }

  bool isTracked(String symbol) {
    return _trackedCoins.contains(symbol);
  }

  List<MarketItem> get trackedMarketItems {
    if (marketData == null) return [];
    return marketData!.items
        .where((item) => _trackedCoins.contains(item.symbol))
        .toList();
  }

  Future<void> loadData({bool isRefresh = false}) async {
    if (!isRefresh) {
      isLoading = true;
      errorMessage = null;
      notifyListeners();
    }

    try {
      final newData = await getMarketData();
      marketData = newData;
      errorMessage = null; // Clear error on success
      _checkAlerts(newData);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void _checkAlerts(MarketData data) {
    for (var item in data.items) {
      if (item.spreadPercent.abs() > alertThreshold) {
        final now = DateTime.now();
        final lastTime = _lastAlertTime[item.symbol];

        if (lastTime == null || now.difference(lastTime) > _alertCooldown) {
          _lastAlertTime[item.symbol] = now;

          final type = item.diff > 0 ? 'Premium' : 'Discount';
          final action = item.diff > 0 ? 'Sell on Bitkub' : 'Buy on Bitkub';

          NotificationService().showNotification(
            id: item.symbol.hashCode,
            title: '${item.symbol} Opportunity! ($type)',
            body:
                'Spread is ${item.spreadPercent.toStringAsFixed(2)}%. $action recommended.',
            payload: item.symbol,
          );
        }
      }
    }
  }
}
