import 'package:hive_flutter/hive_flutter.dart';
import '../models/investment_account.dart';

class StorageService {
  static const String _boxName = 'portfolioBox';
  static const String _accountsKey = 'accounts';
  
  late Box _box;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(_boxName);
  }

  List<InvestmentAccount> getAccounts() {
    final rawList = _box.get(_accountsKey, defaultValue: []);
    if (rawList is List) {
      return rawList.map((e) => InvestmentAccount.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return [];
  }

  Future<void> saveAccount(InvestmentAccount account) async {
    final List<InvestmentAccount> current = getAccounts();
    // Check if exists
    final index = current.indexWhere((element) => element.id == account.id);
    if (index >= 0) {
      current[index] = account;
    } else {
      current.add(account);
    }
    await _saveList(current);
  }
  
  Future<void> deleteAccount(String id) async {
    final List<InvestmentAccount> current = getAccounts();
    current.removeWhere((element) => element.id == id);
    await _saveList(current);
  }

  Future<void> _saveList(List<InvestmentAccount> accounts) async {
    final data = accounts.map((e) => e.toJson()).toList();
    await _box.put(_accountsKey, data);
  }

  // --- Settings ---
  
  Future<void> setProStatus(bool isPro) async {
    await _box.put('isPro', isPro);
  }
  
  bool getProStatus() {
    return _box.get('isPro', defaultValue: false);
  }

  Future<void> setCurrency(String currency) async {
    await _box.put('preferredCurrency', currency);
  }

  String getCurrency() {
    return _box.get('preferredCurrency', defaultValue: 'INR');
  }
}
