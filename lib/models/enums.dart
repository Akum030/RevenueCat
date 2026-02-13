enum InvestmentType {
  equityBroker,
  mutualFund,
  realEstate,
  fdDebt,
  gold,
  cryptoWallet,
  savings,
  other
}

extension InvestmentTypeExtension on InvestmentType {
  String get name {
    switch (this) {
      case InvestmentType.equityBroker:
        return 'Equity Broker';
      case InvestmentType.mutualFund:
        return 'Mutual Funds';
      case InvestmentType.realEstate:
        return 'Real Estate';
      case InvestmentType.fdDebt:
        return 'FD / Debt';
      case InvestmentType.gold:
        return 'Gold / Commodities';
      case InvestmentType.cryptoWallet:
        return 'Crypto Wallet';
      case InvestmentType.savings:
        return 'Savings / Cash';
      case InvestmentType.other:
        return 'Other';
    }
  }
}

enum CryptoChain {
  ethereum,
  solana,
}

extension CryptoChainExtension on CryptoChain {
  String get name {
    switch (this) {
      case CryptoChain.ethereum:
        return 'Ethereum';
      case CryptoChain.solana:
        return 'Solana';
    }
  }
}
