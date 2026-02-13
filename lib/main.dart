import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'services/storage_service.dart';
import 'services/revenue_cat_service.dart';
import 'providers/portfolio_provider.dart';
import 'providers/settings_provider.dart';

import 'screens/onboarding_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/add_account_screen_v2.dart';
import 'screens/add_crypto_wallet_screen_v2.dart';
import 'screens/settings_screen.dart';
import 'screens/subscription_screen.dart';

import 'models/investment_account.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Services
  final storageService = StorageService();
  await storageService.init();

  final revenueCatService = RevenueCatService();
  await revenueCatService.init(); // Async but fire-and-forget logic inside handles no-keys safely-ish

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PortfolioProvider(storageService)),
        ChangeNotifierProvider(
            create: (_) => SettingsProvider(storageService, revenueCatService)..init()),
      ],
      child: const PortfolioApp(),
    ),
  );
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'InvestPulse',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
        textTheme: GoogleFonts.interTextTheme(),
      ),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        if (settings.name == '/') {
          return MaterialPageRoute(
            builder: (ctx) {
              // Simple check: if accounts exist, go to dashboard
              final accounts = Provider.of<PortfolioProvider>(ctx, listen: false).accounts;
              // We need to load accounts first.
              // This is a bit tricky synchronously in build, but for MVP:
              return FutureBuilder(
                future: Provider.of<PortfolioProvider>(ctx, listen: false).loadAccounts(),
                builder: (ctx, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                     return const Scaffold(body: Center(child: CircularProgressIndicator()));
                  }
                  final hasAccounts = Provider.of<PortfolioProvider>(ctx, listen: false).accounts.isNotEmpty;
                  if (hasAccounts) {
                    return const DashboardScreen();
                  } else {
                    return const OnboardingScreen();
                  }
                },
              );
            }
          );
        }
        
        switch (settings.name) {
          case '/dashboard':
            return MaterialPageRoute(builder: (_) => const DashboardScreen());
          case '/add_account':
            final acc = settings.arguments as InvestmentAccount?;
            return MaterialPageRoute(builder: (_) => AddAccountScreenV2(existingAccount: acc));
          case '/add_crypto':
            return MaterialPageRoute(builder: (_) => const AddCryptoScreenV2());
          case '/settings':
            return MaterialPageRoute(builder: (_) => const SettingsScreen());
          case '/subscription':
            return MaterialPageRoute(builder: (_) => const SubscriptionScreen());
          default:
            return MaterialPageRoute(builder: (_) => const OnboardingScreen());
        }
      },
    );
  }
}
