import 'package:flutter/foundation.dart';
import '../models/investment_account.dart';
import '../services/storage_service.dart';
import '../models/enums.dart';

class PortfolioProvider extends ChangeNotifier {
  final StorageService _storageService;
  List<InvestmentAccount> _accounts = [];

  PortfolioProvider(this._storageService);

  List<InvestmentAccount> get accounts => _accounts;

  double get totalInvested => _accounts.fold(0, (sum, item) => sum + item.investedAmount);
  double get totalCurrentValue => _accounts.fold(0, (sum, item) => sum + item.currentValue);
  double get totalProfitLoss => totalCurrentValue - totalInvested;

  // Diversification Map
  Map<InvestmentType, double> get diversification {
    final map = <InvestmentType, double>{};
    for (var acc in _accounts) {
      map[acc.type] = (map[acc.type] ?? 0) + acc.currentValue;
    }
    return map;
  }

  Future<void> loadAccounts() async {
    _accounts = _storageService.getAccounts();
    notifyListeners();
  }

  Future<void> addAccount(InvestmentAccount account) async {
    await _storageService.saveAccount(account);
    await loadAccounts();
  }

  Future<void> updateAccount(InvestmentAccount account) async {
    await _storageService.saveAccount(account);
    await loadAccounts();
  }

  Future<void> deleteAccount(String id) async {
    await _storageService.deleteAccount(id);
    await loadAccounts();
  }
}
