import '../../domain/entities/market_data.dart';

class MarketDataModel extends MarketData {
  const MarketDataModel({
    required super.timestamp,
    required super.usdtRate,
    required super.items,
  });

  factory MarketDataModel.fromJson(Map<String, dynamic> json) {
    return MarketDataModel(
      timestamp: json['timestamp'],
      usdtRate: (json['usdtRate'] as num).toDouble(),
      items: (json['data'] as List)
          .map((i) => MarketItemModel.fromJson(i))
          .toList(),
    );
  }
}

class MarketItemModel extends MarketItem {
  const MarketItemModel({
    required super.symbol,
    required super.bitkubPriceTHB,
    required super.binancePriceUSDT,
    required super.binancePriceTHB,
    required super.spreadPercent,
    required super.diff,
    required super.status,
    required super.bitkubLastUpdated,
    required super.binanceLastUpdated,
    required super.isFrozen,
  });

  factory MarketItemModel.fromJson(Map<String, dynamic> json) {
    return MarketItemModel(
      symbol: json['symbol'],
      bitkubPriceTHB: (json['bitkubPriceTHB'] as num).toDouble(),
      binancePriceUSDT: (json['binancePriceUSDT'] as num).toDouble(),
      binancePriceTHB: (json['binancePriceTHB'] as num).toDouble(),
      spreadPercent: (json['spreadPercent'] as num).toDouble(),
      diff: (json['diff'] as num).toDouble(),
      status: json['status'],
      bitkubLastUpdated: json['bitkubLastUpdated'] as String?,
      binanceLastUpdated: json['binanceLastUpdated'] as String?,
      isFrozen: json['isFrozen'] as int? ?? 0,
    );
  }
}
