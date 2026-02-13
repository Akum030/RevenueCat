import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/portfolio_provider.dart';
import '../providers/settings_provider.dart';
import '../models/enums.dart';
import '../widgets/account_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Refresh data on load
    Future.microtask(() => 
      Provider.of<PortfolioProvider>(context, listen: false).loadAccounts()
    );
  }

  @override
  Widget build(BuildContext context) {
    final portfolio = Provider.of<PortfolioProvider>(context);
    final settings = Provider.of<SettingsProvider>(context);
    final currencyFormat = NumberFormat.simpleCurrency(name: 'INR', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('InvestPulse'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          )
        ],
      ),
      body: portfolio.accounts.isEmpty
        ? const Center(child: Text("No accounts. Add one!"))
        : ListView(
            padding: const EdgeInsets.only(bottom: 80),
            children: [
              // Summary Card
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.blue.shade800,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text('Total Current Value', style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 8),
                    Text(
                      currencyFormat.format(portfolio.totalCurrentValue),
                      style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            const Text('Invested', style: TextStyle(color: Colors.white70)),
                            const SizedBox(height: 4),
                            Text(currencyFormat.format(portfolio.totalInvested), style: const TextStyle(color: Colors.white)),
                          ],
                        ),
                        Column(
                          children: [
                            const Text('P/L', style: TextStyle(color: Colors.white70)),
                            const SizedBox(height: 4),
                            Text(
                              currencyFormat.format(portfolio.totalProfitLoss),
                              style: TextStyle(
                                color: portfolio.totalProfitLoss >= 0 ? Colors.greenAccent : Colors.redAccent,
                                fontWeight: FontWeight.bold
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  ],
                ),
              ),

              // Diversification / Pro Feature
              if (settings.isPro) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Asset Allocation (Pro)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                SizedBox(
                  height: 200,
                  child: PieChart(
                    PieChartData(
                      sections: portfolio.diversification.entries.map((e) {
                        return PieChartSectionData(
                          value: e.value,
                          title: '',
                          color: Colors.primaries[e.key.index % Colors.primaries.length],
                          radius: 50,
                        );
                      }).toList(),
                    ),
                  ),
                ),
                // Risk Alert (Pro Feature)
                if (portfolio.diversification.values.any((val) => val > (portfolio.totalCurrentValue * 0.6)))
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.warning_amber, color: Colors.orange),
                        SizedBox(width: 8),
                        Expanded(child: Text("High Risk: >60% in one asset type.")),
                      ],
                    ),
                  ),
              ] else ...[
                 GestureDetector(
                   onTap: () => Navigator.pushNamed(context, '/subscription'),
                   child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.amber.shade700, Colors.orange.shade600],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.amber.shade300.withOpacity(0.5),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.workspace_premium, color: Colors.white, size: 48),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Unlock Pro Features',
                                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Get advanced charts, risk analysis & more!',
                                  style: TextStyle(color: Colors.white70, fontSize: 13),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'Powered by RevenueCat →',
                                    style: TextStyle(
                                      color: Colors.orange,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                 ),
              ],

              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Accounts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              ...portfolio.accounts.map((acc) => AccountCard(
                account: acc,
                onTap: () {
                  // If crypto, maybe different edit screen, but simplifying to use same
                  Navigator.pushNamed(context, '/add_account', arguments: acc);
                },
              )), 
            ],
          ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'crypto',
            onPressed: () => Navigator.pushNamed(context, '/add_crypto'),
            label: const Text('Crypto'),
            icon: const Icon(Icons.currency_bitcoin),
            backgroundColor: Colors.indigo,
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'manual',
            onPressed: () => Navigator.pushNamed(context, '/add_account'),
            label: const Text('Add Account'),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
