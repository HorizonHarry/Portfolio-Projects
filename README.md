# Arbitrage Hunter

A cryptocurrency arbitrage tracking application designed to identify price spreads between Bitkub and Binance in real-time using public ticker APIs.

The app is functional but not available for public release.
This is a preview of the app.

<img src="./screenshots/AppDemo.gif" width="250" />

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Flutter](https://img.shields.io/badge/Flutter-3.x-blue.svg)
![Node.js](https://img.shields.io/badge/Node.js-v18+-green.svg)

## Features

- Dynamic Arbitrage Tracking: Real-time price comparison across 14+ major symbols (BTC, ETH, XRP, KUB, etc.).
- Tracked Coins Dashboard: Curate your own list of favorite coins. Selections are persisted locally on your device.
- Reversible Profit Calculator: Evaluate potential trades with a directional toggle. Calculate ROI for buying on Bitkub/selling on Binance OR vice versa, including custom fee support.
- Dark Mode Support: Sleek, modern UI that adapts to your system preferences or a manual toggle.
- Stale Data Warning: Built-in reactivity that alerts you if the market data feed is lagging or disconnected.
- Responsive Branding: Custom branding and icons that scale elegantly across different mobile devices.

## Technology Stack

- Frontend: Flutter (3.x)
  - State Management: Provider
  - Persistence: shared_preferences
  - UI: Material 3 with Custom CSS-inspired aesthetics
- Backend: Node.js
  - API Integration: Axios
  - REST API: Express
  - Custom data harmonizer for cross-exchange standardization

## Getting Started

### 1. Backend Setup
```bash
cd backend
npm install
node src/server.js
```
The backend serves harmonized market data on http://localhost:3000.

### 2. Frontend Setup
```bash
# In the project root
flutter pub get
# To run on a connected device
flutter run
```

## Project Structure

- lib/: Flutter frontend components, providers, and models.
- backend/: Node.js server and exchange-specific service logic (binance.js, bitkub.js).
- assets/: Custom branding, logos, and cryptocurrency icons.

## Configuration

You can expand the coin pool by modifying the TARGET_SYMBOLS array in backend/src/services/marketData.js.

---
*Created for personal use and as a portfolio project.*
