import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/investment_account.dart';
import '../models/enums.dart';
import '../providers/portfolio_provider.dart';

class AddAccountScreen extends StatefulWidget {
  final InvestmentAccount? existingAccount;

  const AddAccountScreen({super.key, this.existingAccount});

  @override
  State<AddAccountScreen> createState() => _AddAccountScreenState();
}

class _AddAccountScreenState extends State<AddAccountScreen> {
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
        // Create
        final newAcc = InvestmentAccount(
          name: name,
          type: _selectedType,
          investedAmount: invested,
          currentValue: current,
          notes: _notesCtrl.text,
        );
        await provider.addAccount(newAcc);
      } else {
        // Update
        // Create new object to replace old one (immutabilityish)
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
      
      if (mounted) Navigator.pop(context);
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
              decoration: const InputDecoration(labelText: 'Account Name (e.g. Zerodha)'),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<InvestmentType>(
              value: _selectedType,
              decoration: const InputDecoration(labelText: 'Type'),
              items: InvestmentType.values.map((t) {
                return DropdownMenuItem(value: t, child: Text(t.name));
              }).toList(),
              onChanged: (v) => setState(() => _selectedType = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _investedCtrl,
              decoration: const InputDecoration(labelText: 'Invested Amount'),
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
              decoration: const InputDecoration(labelText: 'Current Value'),
              keyboardType: TextInputType.number,
              // Optional, defaults to invested
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesCtrl,
              decoration: const InputDecoration(labelText: 'Notes (Optional)'),
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: const Text('Save'),
            )
          ],
        ),
      ),
    );
  }
}
