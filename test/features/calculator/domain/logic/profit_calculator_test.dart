import 'package:flutter_test/flutter_test.dart';
import 'package:arbitrage_hunter/features/calculator/domain/logic/profit_calculator.dart';

void main() {
  group('ProfitCalculator', () {
    test('calculateNetProfit returns correct value for simple case', () {
      // Invest 10,000 THB. Buy/sell fees 0%.
      // Buy at 100, Sell at 110.
      // Profit should be 1000.
      final profit = ProfitCalculator.calculateNetProfit(
        investmentTHB: 10000,
        buyPriceTHB: 100,
        sellPriceTHB: 110,
        buyFeePercent: 0,
        sellFeePercent: 0,
      );
      expect(profit, closeTo(1000, 0.01));
    });

    test('calculateNetProfit handles fees correctly', () {
      // Invest 10,000 THB.
      // Buy Fee 1% -> 100 THB fee -> 9900 THB capital.
      // Buy Price 100 -> 99 units.
      // Sell Price 110.
      // Gross Sale = 99 * 110 = 10890.
      // Sell Fee 1% -> 108.9.
      // Net Sale = 10890 - 108.9 = 10781.1.
      // Profit = 10781.1 - 10000 = 781.1.
      final profit = ProfitCalculator.calculateNetProfit(
        investmentTHB: 10000,
        buyPriceTHB: 100,
        sellPriceTHB: 110,
        buyFeePercent: 1.0,
        sellFeePercent: 1.0,
      );
      expect(profit, closeTo(781.1, 0.01));
    });

    test('calculateNetProfit handles loss', () {
      // Invest 1000.
      // Buy at 100, Sell at 90.
      // No fees. Loss should be 100.
      final profit = ProfitCalculator.calculateNetProfit(
        investmentTHB: 1000,
        buyPriceTHB: 100,
        sellPriceTHB: 90,
        buyFeePercent: 0,
        sellFeePercent: 0,
      );
      expect(profit, closeTo(-100, 0.01));
    });
  });
}
