import 'package:flutter/foundation.dart';
import '../services/storage_service.dart';
import '../services/revenue_cat_service.dart';

class SettingsProvider extends ChangeNotifier {
  final StorageService _storageService;
  final RevenueCatService _revenueCatService;

  bool _isSimulatedPro = false;
  bool _isRevenueCatPro = false;

  SettingsProvider(this._storageService, this._revenueCatService);

  bool get isPro => _isSimulatedPro || _isRevenueCatPro;
  bool get isSimulatedPro => _isSimulatedPro;

  Future<void> init() async {
    _isSimulatedPro = _storageService.getProStatus();
    // Check RevenueCat asynchronously
    _checkRevenueCatStatus();
    notifyListeners();
  }

  Future<void> _checkRevenueCatStatus() async {
    // Requires SDK init first
    _isRevenueCatPro = await _revenueCatService.getProStatus();
    notifyListeners();
  }

  Future<void> toggleSimulatedPro(bool value) async {
    _isSimulatedPro = value;
    await _storageService.setProStatus(value);
    notifyListeners();
  }

  Future<void> restorePurchases() async {
    await _revenueCatService.restorePurchases();
    await _checkRevenueCatStatus();
  }
}
