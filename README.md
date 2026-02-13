# InvestPulse 💼📈

A powerful mobile app to track all your investments—brokers, real estate, crypto wallets, and more—in one unified dashboard!

## ✨ Features

### Core Features
- **Manual Investment Tracking**: Add accounts from brokers (Zerodha, Groww), FDs, real estate, gold, and more
- **Crypto Wallet Integration**: Auto-fetch balances from Ethereum & Solana wallets using blockchain APIs
- **Portfolio Dashboard**: See total net worth, P/L, and all accounts at a glance
- **Interactive UI**: Beautiful chip selectors and engaging input fields

### 🌟 Pro Features (RevenueCat Integration)
- **Advanced Asset Allocation**: Interactive pie charts showing portfolio diversification
- **Risk Analysis**: Alerts when portfolio concentration exceeds safe thresholds
- **Top Holdings View**: See your biggest investments instantly
- **Coming Soon**: Price alerts, cloud sync, and more!

## 🛠️ Tech Stack
- **Framework**: Flutter (Dart)
- **State Management**: Provider
- **Persistence**: Hive (NoSQL on-device)
- **Charts**: fl_chart
- **💎 Monetization**: RevenueCat (In-App Subscriptions)
- **APIs**: 
  - Ethereum: Cloudflare public RPC
  - Solana: Official mainnet RPC
  - Prices: CoinGecko API

## 🚀 Setup & Run

**Prerequisites:**
- Flutter SDK installed and in your PATH.

**Installation:**
1. Since the platform folders (`android`, `ios`) were not generated (due to missing Flutter CLI in the environment), please run the following command in this directory:
   ```bash
   flutter create .
   ```
   This will generate the necessary Android and iOS project files while keeping the `lib/` and `pubspec.yaml` intact.

2. Get dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

## RevenueCat Setup
To accept real payments or simulate Pro mode fully with the SDK:
1. Create an app in [RevenueCat](https://www.revenuecat.com/).
2. Create an entitlement identifier `pro_access`.
3. Create an Offering with a package (e.g. Monthly).
4. Get your Public API Key (Android/iOS) and replace `REVENUECAT_API_KEY` in `lib/services/revenue_cat_service.dart`.
