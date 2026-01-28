const axios = require('axios');

// Binance API endpoint
const BINANCE_API_URL = 'https://api.binance.com/api/v3/ticker/price';

const fetchBinancePrices = async (symbol = null) => {
    try {
        const url = symbol ? `${BINANCE_API_URL}?symbol=${symbol}` : BINANCE_API_URL;
        const response = await axios.get(url);
        return response.data;
    } catch (error) {
        console.error('Error fetching Binance prices:', error.message);
        return null;
    }
};

module.exports = {
    fetchBinancePrices
};
