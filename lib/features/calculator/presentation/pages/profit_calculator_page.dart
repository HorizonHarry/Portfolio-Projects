import 'package:flutter/material.dart';
import '../../../../features/dashboard/domain/entities/market_data.dart';
import '../../domain/logic/profit_calculator.dart';

class ProfitCalculatorPage extends StatefulWidget {
  final MarketItem item;

  const ProfitCalculatorPage({super.key, required this.item});

  @override
  State<ProfitCalculatorPage> createState() => _ProfitCalculatorPageState();
}

class _ProfitCalculatorPageState extends State<ProfitCalculatorPage> {
  final TextEditingController _investmentController = TextEditingController(
    text: '10000',
  );
  final TextEditingController _buyFeeController = TextEditingController(
    text: '0.25',
  );
  final TextEditingController _sellFeeController = TextEditingController(
    text: '0.10',
  );
  final TextEditingController _transferFeeController = TextEditingController(
    text: '0',
  );

  double _netProfit = 0.0;
  double _roiPercent = 0.0;
  bool _isBitkubBuy = true; // Default: Buy Bitkub, Sell Binance

  @override
  void initState() {
    super.initState();
    _calculate();
  }

  void _calculate() {
    final investment = double.tryParse(_investmentController.text) ?? 0;
    final buyFee = double.tryParse(_buyFeeController.text) ?? 0;
    final sellFee = double.tryParse(_sellFeeController.text) ?? 0;
    final transferFee = double.tryParse(_transferFeeController.text) ?? 0;

    final buyPrice = _isBitkubBuy
        ? widget.item.bitkubPriceTHB
        : widget.item.binancePriceTHB;
    final sellPrice = _isBitkubBuy
        ? widget.item.binancePriceTHB
        : widget.item.bitkubPriceTHB;

    final profit = ProfitCalculator.calculateNetProfit(
      investmentTHB: investment,
      buyPriceTHB: buyPrice,
      sellPriceTHB: sellPrice,
      buyFeePercent: buyFee,
      sellFeePercent: sellFee,
      transferFeeTHB: transferFee,
    );

    setState(() {
      _netProfit = profit;
      _roiPercent = investment > 0 ? (profit / investment) * 100 : 0;
    });
  }

  void _swapDirection() {
    setState(() {
      _isBitkubBuy = !_isBitkubBuy;
      _calculate();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Theme colors
    final isProfit = _netProfit >= 0;
    final resultColor = isProfit ? Colors.green : Colors.red;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('Calculator: ${widget.item.symbol}'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Image.asset(
              'assets/icons/ArbitrageLogo.png',
              fit: BoxFit.contain,
              width: 40,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildCurrencyInput(
                      controller: _investmentController,
                      label: 'Investment (THB)',
                      icon: Icons.monetization_on_outlined,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildCurrencyInput(
                            controller: _buyFeeController,
                            label: 'Buy Fee (%)',
                            icon: Icons.percent,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildCurrencyInput(
                            controller: _sellFeeController,
                            label: 'Sell Fee (%)',
                            icon: Icons.percent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildCurrencyInput(
                      controller: _transferFeeController,
                      label: 'Transfer/Network Fee (THB)',
                      icon: Icons.remove_circle_outline,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'Market Context',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.withOpacity(0.3)),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildMarketInfo(
                        _isBitkubBuy ? 'Buy (Bitkub)' : 'Buy (Binance)',
                        _isBitkubBuy
                            ? widget.item.bitkubPriceTHB
                            : widget.item.binancePriceTHB,
                      ),
                      const SizedBox(width: 40), // Space for swap button
                      _buildMarketInfo(
                        _isBitkubBuy ? 'Sell (Binance)' : 'Sell (Bitkub)',
                        _isBitkubBuy
                            ? widget.item.binancePriceTHB
                            : widget.item.bitkubPriceTHB,
                      ),
                    ],
                  ),
                  Positioned(
                    child: IconButton(
                      onPressed: _swapDirection,
                      icon: const Icon(Icons.swap_horiz, color: Colors.blue),
                      tooltip: 'Swap Buy/Sell Exchange',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // --- RESULT SECTION ---
            Card(
              color: resultColor.withOpacity(0.1),
              shape: RoundedRectangleBorder(
                side: BorderSide(color: resultColor, width: 2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Text(
                      'Net Profit',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: resultColor.withOpacity(0.8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_netProfit >= 0 ? '+' : ''}${_netProfit.toStringAsFixed(2)} THB',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: resultColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ROI: ${_roiPercent.toStringAsFixed(2)}%',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: resultColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex:
            0, // Not strictly used for navigation here, but keeps consistency
        onTap: (index) {
          // Navigating back usually implies returning to the previous screen
          Navigator.of(context).pop();
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.star), label: 'Tracked'),
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view),
            label: 'All Coins',
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      onChanged: (_) => _calculate(),
    );
  }

  Widget _buildMarketInfo(String label, double price) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(
          price.toStringAsFixed(2),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
