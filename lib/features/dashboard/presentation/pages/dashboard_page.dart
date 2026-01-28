import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../features/calculator/presentation/pages/profit_calculator_page.dart';
import '../providers/market_provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  Timer? _staleCheckTimer;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => Provider.of<MarketProvider>(context, listen: false).loadData(),
    );

    _staleCheckTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {}); // Trigger rebuild to update stale state
      }
    });
  }

  @override
  void dispose() {
    _staleCheckTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
        title: const Text('Tracked Coins'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _loadData(context);
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              _showSettingsDialog(context);
            },
          ),
        ],
      ),
      body: Consumer<MarketProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.marketData == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null && provider.marketData == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${provider.errorMessage}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _loadData(context),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (provider.marketData != null) {
            return RefreshIndicator(
              onRefresh: () async {
                await _loadData(context, isRefresh: true);
                if (context.mounted && provider.errorMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Failed to refresh: ${provider.errorMessage}',
                      ),
                    ),
                  );
                }
              },
              child: _buildDataView(context, provider),
            );
          }

          return const Center(child: Text('No Data'));
        },
      ),
    );
  }

  Future<void> _loadData(BuildContext context, {bool isRefresh = false}) async {
    await Provider.of<MarketProvider>(
      context,
      listen: false,
    ).loadData(isRefresh: isRefresh);
  }

  Widget _buildDataView(BuildContext context, MarketProvider provider) {
    final data = provider.marketData!;

    // Parse UTC timestamp from server
    final lastUpdatedUtc =
        DateTime.tryParse(data.timestamp) ?? DateTime.now().toUtc();
    // Convert to Thai Time (UTC+7)
    final lastUpdatedThai = lastUpdatedUtc.toUtc().add(
      const Duration(hours: 7),
    );
    // Format
    final formattedTime = DateFormat(
      'HH:mm:ss dd/MM/yyyy',
    ).format(lastUpdatedThai);

    final isStale =
        DateTime.now().toUtc().difference(lastUpdatedUtc).inSeconds > 10;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Last Updated: $formattedTime',
                style: TextStyle(color: isStale ? Colors.red : null),
              ),
              if (isStale)
                const Text(
                  '(STALE DATA)',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text('USDT Rate: ${data.usdtRate} THB'),
        ),
        if (provider.trackedMarketItems.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32.0),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.star_border, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No tracked coins',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Go to "All Coins" to add coins to track',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ...provider.trackedMarketItems.map((item) {
          final isPositiveSpread = item.spreadPercent >= 0;
          final logicColor = isPositiveSpread ? Colors.green : Colors.red;
          final color = isStale ? Colors.grey : logicColor;

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProfitCalculatorPage(item: item),
                  ),
                );
              },
              leading: CircleAvatar(
                backgroundColor: Colors.transparent,
                radius: 24,
                child: Image.asset(
                  'assets/icons/${item.symbol.toLowerCase()}.png',
                  errorBuilder: (context, error, stackTrace) {
                    return CircleAvatar(
                      backgroundColor: color.withOpacity(0.1),
                      child: Text(
                        item.symbol,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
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
                        color: item.isFrozen == 1 ? Colors.red : Colors.green,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      item.isFrozen == 1 ? 'IsFrozen=1' : 'IsFrozen=0',
                      style: TextStyle(
                        color: item.isFrozen == 1 ? Colors.red : Colors.green,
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
                  // Bitkub Price Layer
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Bitkub',
                        style: TextStyle(
                          color: Color(0xFF006400), // Deep Green
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        provider.isUSD
                            ? '${NumberFormat("#,##0.00").format(item.bitkubPriceTHB / data.usdtRate)} USD'
                            : '${NumberFormat("#,##0.00").format(item.bitkubPriceTHB)} THB',
                        style: const TextStyle(
                          color: Color(0xFF006400),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  if (item.bitkubLastUpdated != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(
                        'Updated: ${_formatTimestamp(item.bitkubLastUpdated!)}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 10),
                      ),
                    ),
                  const SizedBox(height: 4),
                  // Binance Price Layer
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Binance',
                        style: TextStyle(
                          color: Color(
                            0xFFDAA520,
                          ), // Goldish Yellow (GoldenRod)
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        // Handle case where binance price is 0 (KUB)
                        item.binancePriceTHB > 0
                            ? (provider.isUSD
                                  ? '${NumberFormat("#,##0.00").format(item.binancePriceUSDT)} USD'
                                  : '${NumberFormat("#,##0.00").format(item.binancePriceTHB)} THB')
                            : 'N/A',
                        style: const TextStyle(
                          color: Color(0xFFDAA520),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  if (item.binanceLastUpdated != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(
                        'Updated: ${_formatTimestamp(item.binanceLastUpdated!)}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 10),
                      ),
                    ),
                  const Divider(),
                  // Spread Info
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Spread: ${item.spreadPercent.toStringAsFixed(2)}%',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        provider.isUSD
                            ? 'Diff: ${(item.diff / data.usdtRate).toStringAsFixed(2)} USD'
                            : 'Diff: ${item.diff.toStringAsFixed(2)} THB',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Settings'),
          content: Consumer<MarketProvider>(
            builder: (context, provider, _) {
              final TextEditingController controller = TextEditingController(
                text: provider.alertThreshold.toStringAsFixed(2),
              );
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Currency Toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Currency Display'),
                      ToggleButtons(
                        isSelected: [!provider.isUSD, provider.isUSD],
                        onPressed: (index) {
                          provider.toggleCurrency();
                        },
                        borderRadius: BorderRadius.circular(8),
                        children: const [
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Text('THB'),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Text('USD'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  // Dark Mode Toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Dark Mode'),
                      Switch(
                        value: provider.isDarkMode,
                        onChanged: (value) {
                          provider.toggleDarkMode();
                        },
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  // Alert Threshold
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Alert Threshold (%)'),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Column(
                        children: [
                          IconButton(
                            onPressed: () {
                              double current = provider.alertThreshold;
                              double newVal = (current - 0.5).clamp(0.0, 100.0);
                              provider.setAlertThreshold(newVal);
                              controller.text = newVal.toStringAsFixed(2);
                            },
                            icon: const Icon(Icons.remove_circle_outline),
                            tooltip: '-0.5%',
                          ),
                          const Text('-0.5%', style: TextStyle(fontSize: 10)),
                        ],
                      ),
                      Expanded(
                        child: TextField(
                          controller: controller,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textAlign: TextAlign.center,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            isDense: true,
                          ),
                          onChanged: (value) {
                            final newVal = double.tryParse(value);
                            if (newVal != null) {
                              provider.setAlertThreshold(newVal);
                            }
                          },
                        ),
                      ),
                      Column(
                        children: [
                          IconButton(
                            onPressed: () {
                              double current = provider.alertThreshold;
                              double newVal = (current + 0.5).clamp(0.0, 100.0);
                              provider.setAlertThreshold(newVal);
                              controller.text = newVal.toStringAsFixed(2);
                            },
                            icon: const Icon(Icons.add_circle_outline),
                            tooltip: '+0.5%',
                          ),
                          const Text('+0.5%', style: TextStyle(fontSize: 10)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Triggers if spread > ±${provider.alertThreshold.toStringAsFixed(2)}%',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  String _formatTimestamp(String isoTimestamp) {
    try {
      final utcTime = DateTime.parse(isoTimestamp);
      final thaiTime = utcTime.toUtc().add(const Duration(hours: 7));
      return DateFormat('HH:mm:ss').format(thaiTime);
    } catch (e) {
      return 'N/A';
    }
  }
}
