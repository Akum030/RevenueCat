import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/investment_account.dart';
import '../models/enums.dart';
import '../providers/portfolio_provider.dart';

class AddAccountScreenV2 extends StatefulWidget {
  final InvestmentAccount? existingAccount;

  const AddAccountScreenV2({super.key, this.existingAccount});

  @override
  State<AddAccountScreenV2> createState() => _AddAccountScreenV2State();
}

class _AddAccountScreenV2State extends State<AddAccountScreenV2> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameCtrl;
  late TextEditingController _investedCtrl;
  late TextEditingController _currentCtrl;
  late TextEditingController _notesCtrl;
  
  InvestmentType _selectedType = InvestmentType.equityBroker;

  @override
  void initState() {
    super.initState();
    final acc = widget.existingAccount;
    _nameCtrl = TextEditingController(text: acc?.name ?? '');
    _investedCtrl = TextEditingController(text: acc?.investedAmount.toString() ?? '');
    _currentCtrl = TextEditingController(text: acc?.currentValue.toString() ?? '');
    _notesCtrl = TextEditingController(text: acc?.notes ?? '');
    if (acc != null) {
      _selectedType = acc.type;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _investedCtrl.dispose();
    _currentCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      final name = _nameCtrl.text;
      final invested = double.tryParse(_investedCtrl.text) ?? 0.0;
      final current = double.tryParse(_currentCtrl.text) ?? invested;
      
      final provider = Provider.of<PortfolioProvider>(context, listen: false);

      if (widget.existingAccount == null) {
        final newAcc = InvestmentAccount(
          name: name,
          type: _selectedType,
          investedAmount: invested,
          currentValue: current,
          notes: _notesCtrl.text,
        );
        await provider.addAccount(newAcc);
      } else {
        final updatedAcc = InvestmentAccount(
          id: widget.existingAccount!.id,
          name: name,
          type: _selectedType,
          investedAmount: invested,
          currentValue: current,
          notes: _notesCtrl.text,
          currency: widget.existingAccount!.currency,
          chain: widget.existingAccount!.chain,
          walletAddress: widget.existingAccount!.walletAddress,
        );
        await provider.updateAccount(updatedAcc);
      }
      
      // Navigate to dashboard directly for instant view
      if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
    }
  }

  Future<void> _delete() async {
    if (widget.existingAccount != null) {
      await Provider.of<PortfolioProvider>(context, listen: false).deleteAccount(widget.existingAccount!.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingAccount != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Account' : 'Add Account'),
        actions: [
          if (isEdit)
            IconButton(icon: const Icon(Icons.delete), onPressed: _delete)
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: 'Account Name',
                hintText: 'e.g., Zerodha, Groww, HDFC FD',
                prefixIcon: const Icon(Icons.account_balance_wallet),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 20),
            const Text('Select Investment Type', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: InvestmentType.values.map((type) {
                final isSelected = _selectedType == type;
                return ChoiceChip(
                  label: Text(type.name),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedType = type);
                    }
                  },
                  selectedColor: Colors.blue.shade700,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  avatar: isSelected ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _investedCtrl,
              decoration: InputDecoration(
                labelText: 'Amount Invested',
                hintText: '10000',
                prefixIcon: const Icon(Icons.currency_rupee),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.green.shade50,
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                 if (v == null || v.isEmpty) return 'Required';
                 if (double.tryParse(v) == null) return 'Invalid number';
                 return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _currentCtrl,
              decoration: InputDecoration(
                labelText: 'Current Value',
                hintText: 'Leave empty if same as invested',
                prefixIcon: const Icon(Icons.trending_up),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.orange.shade50,
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesCtrl,
              decoration: InputDecoration(
                labelText: 'Notes (Optional)',
                hintText: 'Any additional details...',
                prefixIcon: const Icon(Icons.note),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('Save Account', style: TextStyle(fontSize: 16)),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
