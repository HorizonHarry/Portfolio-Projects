import 'package:equatable/equatable.dart';

class MarketData extends Equatable {
  final String timestamp;
  final double usdtRate;
  final List<MarketItem> items;

  const MarketData({
    required this.timestamp,
    required this.usdtRate,
    required this.items,
  });

  @override
  List<Object?> get props => [timestamp, usdtRate, items];
}

class MarketItem extends Equatable {
  final String symbol;
  final double bitkubPriceTHB;
  final double binancePriceUSDT;
  final double binancePriceTHB;
  final double spreadPercent;
  final double diff;
  final String status;
  final String? bitkubLastUpdated;
  final String? binanceLastUpdated;
  final int isFrozen; // 0 = not frozen, 1 = frozen

  const MarketItem({
    required this.symbol,
    required this.bitkubPriceTHB,
    required this.binancePriceUSDT,
    required this.binancePriceTHB,
    required this.spreadPercent,
    required this.diff,
    required this.status,
    required this.bitkubLastUpdated,
    required this.binanceLastUpdated,
    required this.isFrozen,
  });

  @override
  List<Object?> get props => [
    symbol,
    bitkubPriceTHB,
    binancePriceUSDT,
    binancePriceTHB,
    spreadPercent,
    diff,
    status,
  ];
}
