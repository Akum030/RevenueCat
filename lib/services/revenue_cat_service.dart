import 'dart:io';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../revenuecat_config.dart';

/// RevenueCat Integration Service
/// This service manages subscription purchases using RevenueCat SDK
/// 
/// DEMO MODE: Works without API keys for testing (use "Simulate Pro Mode" in Settings)
/// PRODUCTION: Add real API keys in lib/revenuecat_config.dart
class RevenueCatService {
  static const _entitlementID = RevenueCatConfig.proEntitlementId;
  bool _initialized = false;

  /// Initialize RevenueCat SDK
  /// Safe to call even without API keys configured
  Future<void> init() async {
    try {
      // Check if API keys are configured
      if (!RevenueCatConfig.isConfigured) {
        print('⚠️  RevenueCat API keys not configured. Running in demo mode.');
        print('📖 See REVENUECAT_SETUP.txt for configuration instructions.');
        print('💡 Use "Simulate Pro Mode" in Settings for testing.');
        return; // Skip initialization if not configured
      }

      await Purchases.setLogLevel(LogLevel.debug);

      PurchasesConfiguration? configuration;
      if (Platform.isAndroid) {
        configuration = PurchasesConfiguration(RevenueCatConfig.androidApiKey);
      } else if (Platform.isIOS) {
        configuration = PurchasesConfiguration(RevenueCatConfig.iosApiKey);
      }

      if (configuration != null) {
        await Purchases.configure(configuration);
        _initialized = true;
        print('✅ RevenueCat initialized successfully!');
      }
    } catch (e) {
      print('❌ RevenueCat initialization failed: $e');
      print('💡 App will work in demo mode. Use "Simulate Pro Mode" in Settings.');
    }
  }

  /// Check if user has Pro subscription
  /// Returns false if not initialized (demo mode)
  Future<bool> getProStatus() async {
    if (!_initialized) {
      return false; // Demo mode - no real subscription
    }

    try {
      CustomerInfo customerInfo = await Purchases.getCustomerInfo();
      return customerInfo.entitlements.all[_entitlementID]?.isActive ?? false;
    } on PlatformException catch (e) {
      print('Error fetching pro status: $e');
      return false;
    }
  }

  /// Restore previous purchases
  /// Safe to call even if not initialized
  Future<void> restorePurchases() async {
    if (!_initialized) {
      throw Exception('RevenueCat not configured. Add API keys in revenuecat_config.dart');
    }

    try {
      await Purchases.restorePurchases();
    } on PlatformException catch (e) {
      print('Error restoring purchases: $e');
      rethrow;
    }
  }

  /// Check if RevenueCat is properly configured and initialized
  bool get isConfigured => _initialized;
}
