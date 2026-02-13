import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/investment_account.dart';
import '../models/enums.dart';
import '../providers/portfolio_provider.dart';
import '../services/crypto_service.dart';

class AddCryptoScreenV2 extends StatefulWidget {
  const AddCryptoScreenV2({super.key});

  @override
  State<AddCryptoScreenV2> createState() => _AddCryptoScreenV2State();
}

class _AddCryptoScreenV2State extends State<AddCryptoScreenV2> {
  final _formKey = GlobalKey<FormState>();
  
  final _addressCtrl = TextEditingController();
  final _labelCtrl = TextEditingController();
  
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

    var address = _addressCtrl.text.trim();
    // Auto-fix: Add 0x prefix for Ethereum if missing
    if (_selectedChain == CryptoChain.ethereum && !address.startsWith('0x')) {
      address = '0x$address';
    }
    final cryptoService = CryptoService();

    try {
      final inrValue = await cryptoService.getWalletBalanceInINR(_selectedChain, address);
      
      final name = _labelCtrl.text.isEmpty 
          ? '${_selectedChain.name} Wallet' 
          : _labelCtrl.text;

      final newAcc = InvestmentAccount(
        name: name,
        type: InvestmentType.cryptoWallet,
        investedAmount: 0,
        currentValue: inrValue,
        walletAddress: address,
        chain: _selectedChain,
        lastUpdated: DateTime.now(),
        notes: 'Auto-fetched via blockchain API',
      );

      if (mounted) {
        await Provider.of<PortfolioProvider>(context, listen: false).addAccount(newAcc);
        // Navigate to dashboard directly for instant update
        Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
      }
    } catch (e) {
      setState(() {
        _error = "Failed to fetch wallet balance. Ensure:\n• Address is correct for ${_selectedChain.name}\n• Device has internet connection\n\nError: $e";
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Crypto Wallet'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.deepPurple.shade700, Colors.deepPurple.shade400],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.currency_bitcoin, color: Colors.white, size: 32),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Enter your wallet address to automatically fetch the balance from the blockchain!',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Select Blockchain', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            Row(
              children: CryptoChain.values.map((chain) {
                final isSelected = _selectedChain == chain;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            chain == CryptoChain.ethereum ? Icons.hexagon : Icons.circle,
                            size: 16,
                            color: isSelected ? Colors.white : Colors.black87,
                          ),
                          const SizedBox(width: 8),
                          Text(chain.name),
                        ],
                      ),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedChain = chain);
                        }
                      },
                      selectedColor: chain == CryptoChain.ethereum ? Colors.purple : Colors.teal,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _addressCtrl,
              decoration: InputDecoration(
                labelText: 'Wallet Address',
                hintText: _selectedChain == CryptoChain.ethereum ? '0x...' : 'Base58 address',
                prefixIcon: const Icon(Icons.account_balance_wallet),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.purple.shade50,
                helperText: _selectedChain == CryptoChain.ethereum 
                  ? 'Ethereum address (42 chars, starts with 0x)'
                  : 'Solana address (32-44 chars)',
                helperMaxLines: 2,
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Address required';
                final trimmed = v.trim();
                if (_selectedChain == CryptoChain.ethereum) {
                  // Allow with or without 0x (we'll auto-add it)
                  if (trimmed.startsWith('0x')) {
                    if (trimmed.length != 42) return 'Ethereum address must be 42 characters';
                  } else {
                    if (trimmed.length != 40) return 'Ethereum address must be 40 chars (0x will be added)';
                  }
                } else if (_selectedChain == CryptoChain.solana) {
                  if (trimmed.length < 32 || trimmed.length > 44) {
                    return 'Invalid Solana address';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _labelCtrl,
              decoration: InputDecoration(
                labelText: 'Wallet Label (Optional)',
                hintText: 'e.g., My Main Wallet',
                prefixIcon: const Icon(Icons.label),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 24),
            if (_error != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  border: Border.all(color: Colors.red.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline, color: Colors.red.shade700),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_error!, style: TextStyle(color: Colors.red.shade900, fontSize: 13))),
                  ],
                ),
              ),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _fetchAndSave,
              icon: _isLoading 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                : const Icon(Icons.download),
              label: Text(_isLoading ? 'Fetching Balance...' : 'Fetch & Save', style: const TextStyle(fontSize: 16)),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                backgroundColor: Colors.deepPurple,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
