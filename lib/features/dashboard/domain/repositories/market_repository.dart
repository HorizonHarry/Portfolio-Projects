import '../entities/market_data.dart';

abstract class MarketRepository {
  Future<MarketData> getMarketData();
}
