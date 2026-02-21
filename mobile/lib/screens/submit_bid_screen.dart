import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/crop_lot_model.dart';
import '../providers/agent_provider.dart';

class SubmitBidScreen extends StatefulWidget {
  final CropLotModel lot;
  const SubmitBidScreen({super.key, required this.lot});

  @override
  State<SubmitBidScreen> createState() => _SubmitBidScreenState();
}

class _SubmitBidScreenState extends State<SubmitBidScreen> {
  final _formKey = GlobalKey<FormState>();
  final _commissionController = TextEditingController();
  final _handlingFeeController = TextEditingController();

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final agentProvider = Provider.of<AgentProvider>(context, listen: false);
    final success = await agentProvider.submitBid(
      lotId: widget.lot.id,
      commissionPercent: double.parse(_commissionController.text),
      handlingFee: double.parse(_handlingFeeController.text),
    );

    if (success) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bid submitted successfully!'), backgroundColor: Colors.green),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to submit bid. You may have already bid on this lot.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Submit Mandi Bid')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bidding for: ${widget.lot.cropType}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 8),
                    Text('Quantity: ${widget.lot.quantity} Quintals'),
                    Text('Farmer Location: ${widget.lot.location ?? "Unknown"}'),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _commissionController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Commission Percentage (%)',
                  hintText: 'e.g. 2.5',
                  prefixIcon: Icon(Icons.percent),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Required';
                  if (double.tryParse(val) == null) return 'Invalid number';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _handlingFeeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Total Handling Fee (₹)',
                  hintText: 'e.g. 500',
                  prefixIcon: Icon(Icons.payments),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Required';
                  if (double.tryParse(val) == null) return 'Invalid number';
                  return null;
                },
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                child: Consumer<AgentProvider>(
                  builder: (context, provider, _) {
                    return ElevatedButton(
                      onPressed: provider.isLoading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: provider.isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Submit Competitive Bid', style: TextStyle(fontSize: 16)),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
