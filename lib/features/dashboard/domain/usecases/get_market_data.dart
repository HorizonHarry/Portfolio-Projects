import '../entities/market_data.dart';
import '../repositories/market_repository.dart';

class GetMarketData {
  final MarketRepository repository;

  GetMarketData(this.repository);

  Future<MarketData> call() async {
    return await repository.getMarketData();
  }
}
