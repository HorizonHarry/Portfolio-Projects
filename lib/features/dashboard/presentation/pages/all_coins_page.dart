import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/market_provider.dart';
import 'package:intl/intl.dart';

class AllCoinsPage extends StatelessWidget {
  const AllCoinsPage({super.key});

  String _formatNumber(double value) {
    final formatter = NumberFormat('#,##0.00');
    return formatter.format(value);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MarketProvider>(context);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leadingWidth: MediaQuery.of(context).size.width * 0.20,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12.0),
          child: Image.asset(
            'assets/icons/ArbitrageLogo.png',
            fit: BoxFit.contain,
          ),
        ),
        title: const Text('All Coins'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => provider.loadData(isRefresh: true),
          ),
        ],
      ),
      body: provider.isLoading && provider.marketData == null
          ? const Center(child: CircularProgressIndicator())
          : provider.errorMessage != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(provider.errorMessage!),
                  ElevatedButton(
                    onPressed: () => provider.loadData(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () => provider.loadData(isRefresh: true),
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: provider.marketData?.items.length ?? 0,
                itemBuilder: (context, index) {
                  final item = provider.marketData!.items[index];
                  final isTracked = provider.isTracked(item.symbol);

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blueGrey.shade100,
                        child: Image.asset(
                          'assets/icons/${item.symbol.toLowerCase()}.png',
                          width: 32,
                          height: 32,
                          errorBuilder: (context, error, stackTrace) {
                            return Text(
                              item.symbol[0],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          },
                        ),
                      ),
                      title: Row(
                        children: [
                          Text(
                            item.symbol,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: item.isFrozen == 1
                                  ? Colors.red.withOpacity(0.2)
                                  : Colors.green.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: item.isFrozen == 1
                                    ? Colors.red
                                    : Colors.green,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              item.isFrozen == 1 ? 'isFrozen=1' : 'isFrozen=0',
                              style: TextStyle(
                                color: item.isFrozen == 1
                                    ? Colors.red
                                    : Colors.green,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          Text(
                            'Bitkub: ฿${_formatNumber(item.bitkubPriceTHB)}',
                            style: const TextStyle(
                              color: Color(0xFF2E7D32),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Binance: ฿${_formatNumber(item.binancePriceTHB)}',
                            style: const TextStyle(
                              color: Color(0xFFF57C00),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Spread: ${item.spreadPercent.toStringAsFixed(2)}%',
                            style: TextStyle(
                              color: item.spreadPercent >= 0
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: Icon(
                          isTracked ? Icons.star : Icons.star_border,
                          color: isTracked ? Colors.amber : Colors.grey,
                          size: 32,
                        ),
                        onPressed: () {
                          provider.toggleTrackedCoin(item.symbol);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isTracked
                                    ? '${item.symbol} removed from tracked'
                                    : '${item.symbol} added to tracked',
                              ),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
