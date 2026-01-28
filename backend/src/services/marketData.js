const { fetchBitkubPrices } = require('./bitkub');
const { fetchBinancePrices } = require('./binance');

const TARGET_SYMBOLS = [
    'BTC',   // Bitcoin
    'ETH',   // Ethereum
    'XRP',   // Ripple
    'KUB',   // Bitkub Coin (local only)
    'ADA',   // Cardano
    'SOL',   // Solana
    'DOGE',  // Dogecoin
    'MATIC', // Polygon
    'DOT',   // Polkadot
    'LINK',  // Chainlink
    'AVAX',  // Avalanche
    'UNI',   // Uniswap
    'ATOM',  // Cosmos
    'LTC'    // Litecoin
];

const getArbitrageData = async () => {
    const [bitkubData, binanceData] = await Promise.all([
        fetchBitkubPrices(),
        fetchBinancePrices()
    ]);

    if (!bitkubData || !binanceData) {
        throw new Error('Failed to fetch market data');
    }

    const usdtThbPair = bitkubData['THB_USDT'];
    if (!usdtThbPair) {
        throw new Error('USDT/THB pair not found on Bitkub');
    }
    const usdtToThbRate = usdtThbPair.last;

    const result = {
        timestamp: new Date().toISOString(),
        usdtRate: usdtToThbRate,
        data: []
    };

    TARGET_SYMBOLS.forEach(symbol => {
        // Bitkub: THB_BTC, THB_ETH ...
        const bitkubPairKey = `THB_${symbol}`;
        const bitkubPairData = bitkubData[bitkubPairKey];

        const binanceSymbol = `${symbol}USDT`;
        const binancePairData = binanceData.find(item => item.symbol === binanceSymbol);

        if (bitkubPairData && binancePairData) {
            const bitkubPriceTHB = bitkubPairData.last;
            const binancePriceUSDT = parseFloat(binancePairData.price);

            // Debug: Log to verify we're reading fresh data
            if (symbol === 'BTC') {
                console.log(`[${new Date().toISOString()}] BTC Data:`);
                console.log(`  Bitkub 'last': ${bitkubPriceTHB}`);
                console.log(`  Bitkub isFrozen: ${bitkubPairData.isFrozen}`);
                console.log(`  Binance price: ${binancePriceUSDT}`);
            }

            const binancePriceTHB = binancePriceUSDT * usdtToThbRate;
            const diff = bitkubPriceTHB - binancePriceTHB;
            const spreadPercent = (diff / bitkubPriceTHB) * 100;

            result.data.push({
                symbol,
                bitkubPriceTHB,
                binancePriceUSDT,
                binancePriceTHB, // Calculated
                spreadPercent,
                diff,  // Premium/Discount value
                status: diff > 0 ? 'PREMIUM' : 'DISCOUNT', // Local > Global = Premium
                bitkubLastUpdated: bitkubPairData.timestamp ? new Date(bitkubPairData.timestamp * 1000).toISOString() : new Date().toISOString(),
                binanceLastUpdated: new Date().toISOString(),
                isFrozen: bitkubPairData.isFrozen || 0 // 0 = not frozen, 1 = frozen
            });
        } else if (bitkubPairData) {
            // Case for coins like KUB (Bitkub Chain) which might not be on Binance
            const bitkubPriceTHB = bitkubPairData.last;
            result.data.push({
                symbol,
                bitkubPriceTHB,
                binancePriceUSDT: 0,
                binancePriceTHB: 0,
                spreadPercent: 0,
                diff: 0,
                status: 'LOCAL ONLY',
                bitkubLastUpdated: bitkubPairData.timestamp ? new Date(bitkubPairData.timestamp * 1000).toISOString() : new Date().toISOString(),
                binanceLastUpdated: null,
                isFrozen: bitkubPairData.isFrozen || 0
            });
        }
    });

    return result;
};

module.exports = {
    getArbitrageData
};
