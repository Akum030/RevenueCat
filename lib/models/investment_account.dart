import 'package:uuid/uuid.dart';
import 'enums.dart';

class InvestmentAccount {
  final String id;
  String name;
  InvestmentType type;
  double investedAmount;
  double currentValue;
  String? currency;
  String? notes;
  
  // Specific to Crypto
  String? walletAddress;
  CryptoChain? chain;
  DateTime? lastUpdated;

  InvestmentAccount({
    String? id,
    required this.name,
    required this.type,
    required this.investedAmount,
    required this.currentValue,
    this.currency = 'INR',
    this.notes,
    this.walletAddress,
    this.chain,
    this.lastUpdated,
  }) : id = id ?? const Uuid().v4();

  factory InvestmentAccount.fromJson(Map<dynamic, dynamic> json) {
    return InvestmentAccount(
      id: json['id'],
      name: json['name'],
      type: InvestmentType.values[json['typeIndex'] ?? 0],
      investedAmount: (json['investedAmount'] as num).toDouble(),
      currentValue: (json['currentValue'] as num).toDouble(),
      currency: json['currency'],
      notes: json['notes'],
      walletAddress: json['walletAddress'],
      chain: json['chainIndex'] != null ? CryptoChain.values[json['chainIndex']] : null,
      lastUpdated: json['lastUpdated'] != null ? DateTime.tryParse(json['lastUpdated']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'typeIndex': type.index,
      'investedAmount': investedAmount,
      'currentValue': currentValue,
      'currency': currency,
      'notes': notes,
      'walletAddress': walletAddress,
      'chainIndex': chain?.index,
      'lastUpdated': lastUpdated?.toIso8601String(),
    };
  }

  double get profitLoss => currentValue - investedAmount;
  double get profitLossPercentage => investedAmount == 0 ? 0 : (profitLoss / investedAmount) * 100;
}
