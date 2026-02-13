/// RevenueCat Configuration
/// 
/// To activate real subscriptions:
/// 1. Go to https://www.revenuecat.com/
/// 2. Create a free account
/// 3. Add your app (Package: com.example.portfolio_x_ray)
/// 4. Get your API keys from: Project Settings → API Keys
/// 5. Replace the keys below
/// 
/// For demo/testing: Leave as is and use "Simulate Pro Mode" in Settings!

class RevenueCatConfig {
  // 🔑 STEP 1: Replace with your Android API Key from RevenueCat Dashboard
  // Format: appl_xxxxxxxxxxxxxxxxxx
  static const String androidApiKey = 'YOUR_ANDROID_API_KEY_HERE';
  
  // 🔑 STEP 2: Replace with your iOS API Key from RevenueCat Dashboard (if building for iOS)
  // Format: appl_xxxxxxxxxxxxxxxxxx
  static const String iosApiKey = 'YOUR_IOS_API_KEY_HERE';
  
  // ✅ Entitlement identifier (must match RevenueCat Dashboard)
  static const String proEntitlementId = 'pro_access';
  
  // ✅ Check if API keys are configured
  static bool get isConfigured {
    return androidApiKey != 'YOUR_ANDROID_API_KEY_HERE' && 
           androidApiKey.isNotEmpty;
  }
  
  // Product identifiers (must match Google Play Console & RevenueCat)
  static const String monthlyProductId = 'monthly_pro_subscription';
  static const String yearlyProductId = 'yearly_pro_subscription';
}
