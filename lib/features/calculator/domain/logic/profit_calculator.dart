class ProfitCalculator {
  /// Calculates the Net Profit.
  ///
  /// [investmentTHB]: The initial amount in THB.
  /// [buyPriceTHB]: The price at which you buy on the Local Exchange (Bitkub).
  /// [sellPriceTHB]: The price at which you sell on the Global Exchange (converted to THB).
  /// [buyFeePercent]: Trading fee percentage for buying (e.g., 0.25).
  /// [sellFeePercent]: Trading fee percentage for selling (e.g., 0.1 for Binance).
  /// [transferFeeTHB]: Fixed fee for withdrawal/network transfer (optional).
  static double calculateNetProfit({
    required double investmentTHB,
    required double buyPriceTHB,
    required double sellPriceTHB,
    double buyFeePercent = 0.25,
    double sellFeePercent = 0.1,
    double transferFeeTHB = 0.0,
  }) {
    // 1. Buy Asset
    // Fee is deducted from the investment amount typically, or added on top.
    // Assuming fee is deducted from trade value:
    // Amount bought = (Investment - BuyFee) / BuyPrice

    // Let's assume standard exchange behavior:
    // Fee is charged on the transaction volume.
    // If I invest 10,000 THB:
    // Fee = 10,000 * 0.25% = 25 THB.
    // Remaining for asset = 9,975 THB.
    double feeBuy = investmentTHB * (buyFeePercent / 100);
    double remainingCapital = investmentTHB - feeBuy;

    // Asset Amount (e.g., BTC)
    double assetAmount = remainingCapital / buyPriceTHB;

    // 2. Transfer (if any implied logic, mostly just fees here)
    // Transfer fees are usually fixed asset amounts (e.g. 0.0005 trade).
    // For simplicity per spec "Include Withdrawal/Network Fees", we'll treat as THB equivelant deduction or just deduction from potential.
    // Let's deduct the transfer fee value from the *current value* of the asset before selling, or just subtract simple cost.
    // Simplified model: Deduct fixed cost from the final result.

    // 3. Sell Asset
    // Gross Sale Value = AssetAmount * SellPriceTHB
    double grossSaleFirst = assetAmount * sellPriceTHB;

    // Sell Fee
    double feeSell = grossSaleFirst * (sellFeePercent / 100);
    double netSale = grossSaleFirst - feeSell;

    // 4. Subtract Fixed Transfer Costs
    double finalAmount = netSale - transferFeeTHB;

    return finalAmount - investmentTHB;
  }

  /// KPI: Break Even Spread (%)
  /// How much higher does the global price need to be to cover all fees?
  static double calculateBreakEvenSpread({
    required double buyFeePercent,
    required double sellFeePercent,
    // Transfer fees make break-even depend on volume, so this is an approximation ignoring fixed fees
    // or assuming a specific volume.
  }) {
    // Simplify: (1 - BuyFee)(1 + Spread)(1 - SellFee) >= 1
    // approximation: Spread >= BuyFee + SellFee
    return buyFeePercent + sellFeePercent;
  }
}
