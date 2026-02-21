import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/crop_lot_model.dart';
import '../providers/logistics_provider.dart';

class SubmitLogisticsBidScreen extends StatefulWidget {
  final CropLotModel lot;
  const SubmitLogisticsBidScreen({super.key, required this.lot});

  @override
  State<SubmitLogisticsBidScreen> createState() => _SubmitLogisticsBidScreenState();
}

class _SubmitLogisticsBidScreenState extends State<SubmitLogisticsBidScreen> {
  final _formKey = GlobalKey<FormState>();
  final _costController = TextEditingController();
  final _timeController = TextEditingController();

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<LogisticsProvider>(context, listen: false);
    final success = await provider.submitBid(
      lotId: widget.lot.id,
      costPerKm: double.parse(_costController.text),
      estimatedTime: int.parse(_timeController.text),
    );

    if (success) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Logistics bid submitted!'), backgroundColor: Colors.green),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to submit bid.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Submit Logistics Bid')),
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
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Transporting: ${widget.lot.cropType}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 8),
                    Text('Quantity: ${widget.lot.quantity} Quintals'),
                    Text('Origin: ${widget.lot.location ?? "Unknown"}'),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _costController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Cost per KM (₹)',
                  hintText: 'e.g. 10.0',
                  prefixIcon: Icon(Icons.local_shipping),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _timeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Estimated Time (Hours)',
                  hintText: 'e.g. 4',
                  prefixIcon: Icon(Icons.timer),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                child: Consumer<LogisticsProvider>(
                  builder: (context, provider, _) {
                    return ElevatedButton(
                      onPressed: provider.isLoading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: provider.isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Submit Transport Bid', style: TextStyle(fontSize: 16)),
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
