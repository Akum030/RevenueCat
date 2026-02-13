import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // Pro Status Banner
          if (!settings.isPro)
            Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.amber.shade700, Colors.orange.shade600],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: const Icon(Icons.workspace_premium, color: Colors.white, size: 32),
                title: const Text('Upgrade to Pro', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: const Text('Unlock all premium features', style: TextStyle(color: Colors.white70)),
                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white),
                onTap: () => Navigator.pushNamed(context, '/subscription'),
              ),
            ),
          
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Account', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          ),

          ListTile(
            title: const Text('Pro Status'),
            subtitle: Text(settings.isPro ? 'Active ✨' : 'Free Plan'),
            trailing: settings.isPro 
              ? const Icon(Icons.check_circle, color: Colors.green)
              : const Icon(Icons.cancel, color: Colors.grey),
            onTap: settings.isPro ? null : () => Navigator.pushNamed(context, '/subscription'),
          ),
          
          const Divider(),
          
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Developer Options', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          ),

          SwitchListTile(
            title: const Text('Simulate Pro Mode'),
            subtitle: const Text('For testing without subscription'),
            value: settings.isSimulatedPro,
            onChanged: (val) => settings.toggleSimulatedPro(val),
          ),
          
          ListTile(
            title: const Text('Restore Purchases'),
            subtitle: const Text('Sync your subscription from App Store/Play Store'),
            leading: const Icon(Icons.restore),
            onTap: () async {
              await settings.restorePurchases();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Restored purchases.'))
              );
            },
          ),
          
          const Divider(),
          
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('About', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          ),

          const ListTile(
            title: Text('App Name'),
            subtitle: Text('InvestPulse'),
          ),
          const ListTile(
            title: Text('Version'),
            subtitle: Text('1.0.0'),
          ),
          ListTile(
            title: const Text('Powered by RevenueCat'),
            subtitle: const Text('Subscription management SDK'),
            leading: const Icon(Icons.shopping_bag),
            onTap: () => Navigator.pushNamed(context, '/subscription'),
          ),
        ],
      ),
    );
  }
}
