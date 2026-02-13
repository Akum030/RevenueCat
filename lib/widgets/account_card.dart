import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/investment_account.dart';
import '../models/enums.dart';

class AccountCard extends StatelessWidget {
  final InvestmentAccount account;
  final VoidCallback onTap;

  const AccountCard({super.key, required this.account, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.simpleCurrency(name: account.currency ?? 'INR', decimalDigits: 0);
    final isProfit = account.profitLoss >= 0;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: Colors.blue.withOpacity(0.1),
          child: Icon(_getIconForType(account.type), color: Colors.blue),
        ),
        title: Text(account.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(account.type.name),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              currencyFormat.format(account.currentValue),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              '${isProfit ? '+' : ''}${currencyFormat.format(account.profitLoss)} (${account.profitLossPercentage.toStringAsFixed(1)}%)',
              style: TextStyle(
                color: isProfit ? Colors.green : Colors.red,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconForType(InvestmentType type) {
    switch (type) {
      case InvestmentType.equityBroker: return Icons.show_chart;
      case InvestmentType.mutualFund: return Icons.pie_chart;
      case InvestmentType.realEstate: return Icons.home;
      case InvestmentType.fdDebt: return Icons.account_balance;
      case InvestmentType.gold: return Icons.monetization_on;
      case InvestmentType.cryptoWallet: return Icons.currency_bitcoin;
      case InvestmentType.savings: return Icons.savings;
      case InvestmentType.other: return Icons.category;
    }
  }
}
