import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/constants/constants.dart';
import '../models/market_data_model.dart';

abstract class MarketRemoteDataSource {
  Future<MarketDataModel> getMarketData();
}

class MarketRemoteDataSourceImpl implements MarketRemoteDataSource {
  final http.Client client;

  MarketRemoteDataSourceImpl({required this.client});

  @override
  Future<MarketDataModel> getMarketData() async {
    // Add timestamp to prevent caching
    final url =
        '${AppConstants.apiUrl}?_t=${DateTime.now().millisecondsSinceEpoch}';

    final response = await client.get(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'Cache-Control': 'no-cache, no-store, must-revalidate',
        'Pragma': 'no-cache',
        'Expires': '0',
      },
    );

    if (response.statusCode == 200) {
      return MarketDataModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Server Error');
    }
  }
}
