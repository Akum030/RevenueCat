import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/investment_account.dart';
import '../models/enums.dart';
import '../providers/portfolio_provider.dart';
import '../services/crypto_service.dart';

class AddCryptoScreen extends StatefulWidget {
  const AddCryptoScreen({super.key});

  @override
  State<AddCryptoScreen> createState() => _AddCryptoScreenState();
}

class _AddCryptoScreenState extends State<AddCryptoScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _addressCtrl = TextEditingController();
  final _labelCtrl = TextEditingController(); // Optional name
  
  CryptoChain _selectedChain = CryptoChain.ethereum;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _addressCtrl.dispose();
    _labelCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchAndSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    final address = _addressCtrl.text.trim();
    final cryptoService = CryptoService();

    try {
      // 1. Fetch
      final inrValue = await cryptoService.getWalletBalanceInINR(_selectedChain, address);
      
      // 2. Save
      final name = _labelCtrl.text.isEmpty 
          ? '${_selectedChain.name} Wallet' 
          : _labelCtrl.text;

      final newAcc = InvestmentAccount(
        name: name,
        type: InvestmentType.cryptoWallet,
        investedAmount: 0, // Assume 0 cost basis for now as we track current value
        currentValue: inrValue,
        walletAddress: address,
        chain: _selectedChain,
        lastUpdated: DateTime.now(),
        notes: 'Auto-fetched via API',
      );

      if (mounted) {
        await Provider.of<PortfolioProvider>(context, listen: false).addAccount(newAcc);
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() {
        _error = "Failed to fetch wallet contents. Ensure address is correct and valid on ${_selectedChain.name}. Error: $e";
      });
      // Optionally could show a manual entry dialog here
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Crypto Wallet')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
             DropdownButtonFormField<CryptoChain>(
              value: _selectedChain,
              decoration: const InputDecoration(labelText: 'Chain'),
              items: CryptoChain.values.map((t) {
                return DropdownMenuItem(value: t, child: Text(t.name));
              }).toList(),
              onChanged: (v) => setState(() => _selectedChain = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _addressCtrl,
              decoration: const InputDecoration(
                labelText: 'Public Address',
                hintText: '0x... or Base58',
                prefixIcon: Icon(Icons.wallet),
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Address required';
                // Ethereum: 42 chars (0x + 40 hex), Solana: 32-44 chars base58
                if (_selectedChain == CryptoChain.ethereum && (v.length != 42 || !v.startsWith('0x'))) {
                  return 'Invalid Ethereum address (must start with 0x and be 42 chars)';
                }
                if (_selectedChain == CryptoChain.solana && (v.length < 32 || v.length > 44)) {
                  return 'Invalid Solana address (32-44 characters)';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _labelCtrl,
              decoration: const InputDecoration(labelText: 'Label (Optional)'),
            ),
            const SizedBox(height: 24),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            ElevatedButton(
              onPressed: _isLoading ? null : _fetchAndSave,
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: _isLoading 
                ? const CircularProgressIndicator(color: Colors.white) 
                : const Text('Fetch & Save'),
            ),
          ],
        ),
      ),
    );
  }
}
