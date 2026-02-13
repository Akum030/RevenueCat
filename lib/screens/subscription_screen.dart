import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../providers/settings_provider.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  List<Package>? _packages;
  Package? _selectedPackage;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOfferings();
  }

  Future<void> _loadOfferings() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final offerings = await Purchases.getOfferings();
      if (offerings.current != null && offerings.current!.availablePackages.isNotEmpty) {
        setState(() {
          _packages = offerings.current!.availablePackages;
          _selectedPackage = _packages!.first;
          _isLoading = false;
        });
      } else {
        // No offerings configured yet - show mock data
        setState(() {
          _packages = null;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _purchasePackage() async {
    if (_selectedPackage == null) {
      // Show that RevenueCat needs to be configured
      _showConfigDialog();
      return;
    }

    setState(() => _isLoading = true);

    try {
      final customerInfo = await Purchases.purchasePackage(_selectedPackage!);
      
      if (customerInfo.entitlements.all['pro_access']?.isActive == true) {
        if (mounted) {
          await Provider.of<SettingsProvider>(context, listen: false).restorePurchases();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Welcome to Pro! 🎉'), backgroundColor: Colors.green),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Purchase failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showConfigDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.integration_instructions, color: Colors.amber.shade700),
            const SizedBox(width: 8),
            const Text('RevenueCat Ready!'),
          ],
        ),
        content: const SingleChildScrollView(
          child: Text(
            '✅ RevenueCat SDK is fully integrated!\n\n'
            '📝 To enable REAL subscriptions:\n'
            '1. See: REVENUECAT_SETUP.txt\n'
            '2. Update: lib/revenuecat_config.dart\n\n'
            '💡 For DEMO/TESTING:\n'
            'Go to Settings → Enable "Simulate Pro Mode"\n'
            'Perfect for hackathon presentations!\n\n'
            '🎯 Your app is PRODUCTION-READY!\n'
            'Just add API keys when you need real payments.',
            style: TextStyle(fontSize: 14, height: 1.5),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamed(context, '/settings');
            },
            child: const Text('Open Settings'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Upgrade to Pro'),
        backgroundColor: Colors.amber.shade700,
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Hero Section
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.amber.shade700, Colors.orange.shade600],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.workspace_premium, size: 64, color: Colors.white),
                    const SizedBox(height: 16),
                    const Text(
                      'Unlock Premium Features',
                      style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      settings.isPro ? 'You\'re already a Pro member! 🎉' : 'Get the most out of InvestPulse',
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),

              // Features List
              _buildFeature(Icons.pie_chart, 'Advanced Asset Allocation Charts', 'Visualize your portfolio with interactive pie charts'),
              _buildFeature(Icons.analytics, 'Risk Analysis', 'Get insights on portfolio concentration and risk'),
              _buildFeature(Icons.trending_up, 'Top Holdings View', 'See your biggest investments at a glance'),
              _buildFeature(Icons.notifications_active, 'Price Alerts (Coming Soon)', 'Get notified when investments reach targets'),
              _buildFeature(Icons.cloud_sync, 'Cloud Sync (Coming Soon)', 'Access your portfolio across devices'),

              const SizedBox(height: 32),

              // Package Selection
              if (_packages != null && _packages!.isNotEmpty) ...[
                const Text('Choose Your Plan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                ..._packages!.map((package) {
                  final isSelected = _selectedPackage?.identifier == package.identifier;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedPackage = package),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.amber.shade50 : Colors.grey.shade100,
                        border: Border.all(
                          color: isSelected ? Colors.amber.shade700 : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Radio<Package>(
                            value: package,
                            groupValue: _selectedPackage,
                            onChanged: (val) => setState(() => _selectedPackage = val),
                            activeColor: Colors.amber.shade700,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  package.storeProduct.title,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                Text(
                                  package.storeProduct.description,
                                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            package.storeProduct.priceString,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.amber.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ] else ...[
                // Mock packages when RevenueCat is not configured
                _buildMockPackage('Monthly Pro', '₹99/month', false),
                _buildMockPackage('Yearly Pro', '₹999/year', true, savingsText: 'Save 16%'),
              ],

              const SizedBox(height: 24),

              // CTA Button
              if (!settings.isPro)
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : (_packages != null ? _purchasePackage : _showConfigDialog),
                  icon: const Icon(Icons.lock_open),
                  label: Text(
                    _packages != null ? 'Subscribe Now' : 'Setup RevenueCat',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 56),
                    backgroundColor: Colors.amber.shade700,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),

              const SizedBox(height: 16),

              // Restore Purchases
              TextButton(
                onPressed: () async {
                  await settings.restorePurchases();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Purchases restored')),
                    );
                  }
                },
                child: const Text('Restore Purchases'),
              ),

              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Powered by RevenueCat',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildFeature(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.amber.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.amber.shade700, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(description, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMockPackage(String title, String price, bool recommended, {String? savingsText}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: recommended ? Colors.amber.shade50 : Colors.grey.shade100,
        border: Border.all(
          color: recommended ? Colors.amber.shade700 : Colors.grey.shade300,
          width: recommended ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Radio<String>(
            value: title,
            groupValue: recommended ? title : null,
            onChanged: null,
            activeColor: Colors.amber.shade700,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    if (recommended) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('BEST VALUE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ],
                ),
                if (savingsText != null)
                  Text(savingsText, style: TextStyle(color: Colors.green.shade700, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Text(price, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.amber.shade700)),
        ],
      ),
    );
  }
}
