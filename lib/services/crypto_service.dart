import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/enums.dart';

class CryptoService {
  // CoinGecko Simple Price API
  static const String _priceUrl = 'https://api.coingecko.com/api/v3/simple/price';

  /// Returns value in INR
  Future<double> getWalletBalanceInINR(CryptoChain chain, String address) async {
    try {
      double tokenBalance = 0.0;
      String coinId = '';

      if (chain == CryptoChain.ethereum) {
        tokenBalance = await _getEthBalance(address);
        coinId = 'ethereum';
      } else if (chain == CryptoChain.solana) {
        tokenBalance = await _getSolBalance(address);
        coinId = 'solana';
      }

      if (tokenBalance == 0) return 0.0;

      // Fetch Price
      final priceInInr = await _fetchTokenPriceInINR(coinId);
      return tokenBalance * priceInInr;
    } catch (e) {
      print('Crypto Fetch Error: $e');
      rethrow;
    }
  }

  Future<double> _getEthBalance(String address) async {
    const rpc = 'https://cloudflare-eth.com';
    final payload = {
      "jsonrpc": "2.0",
      "method": "eth_getBalance",
      "params": [address, "latest"],
      "id": 1
    };
    
    final response = await http.post(
      Uri.parse(rpc),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['result'] != null) {
        // Result is hex string in wei
        final hex = json['result'] as String;
        final wei = BigInt.parse(hex);
        return wei / BigInt.from(10).pow(18); // Convert Wei to Eth
      }
    }
    throw Exception('Failed to fetch ETH balance');
  }

  Future<double> _getSolBalance(String address) async {
    const rpc = 'https://api.mainnet-beta.solana.com';
    final payload = {
      "jsonrpc": "2.0",
      "id": 1,
      "method": "getBalance",
      "params": [address]
    };
    
    final response = await http.post(
      Uri.parse(rpc),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['result'] != null) {
        // Result is lamports (integer)
        final lamports = json['result']['value'] as int;
        return lamports / 1000000000; // 1 SOL = 10^9 Lamports
      }
    }
    throw Exception('Failed to fetch SOL balance');
  }

  Future<double> _fetchTokenPriceInINR(String coinId) async {
    final uri = Uri.parse('$_priceUrl?ids=$coinId&vs_currencies=inr');
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data[coinId]['inr'] as num).toDouble();
    }
    return 0.0; // Fail silent or 0
  }
}
