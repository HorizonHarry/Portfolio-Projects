const axios = require('axios');

const BITKUB_API_URL = 'https://api.bitkub.com/api/market/ticker';

const fetchBitkubPrices = async () => {
    try {
        const response = await axios.get(`${BITKUB_API_URL}?_=${Date.now()}`);
        return response.data;
    } catch (error) {
        console.error('Error fetching Bitkub prices:', error.message);
        return null;
    }
};

module.exports = {
    fetchBitkubPrices
};
