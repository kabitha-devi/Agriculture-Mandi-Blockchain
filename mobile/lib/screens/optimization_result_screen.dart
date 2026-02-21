import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/optimization_provider.dart';
import '../models/crop_lot_model.dart';
import 'best_offer_screen.dart';

class OptimizationResultScreen extends StatefulWidget {
  final CropLotModel lot;
  const OptimizationResultScreen({super.key, required this.lot});

  @override
  State<OptimizationResultScreen> createState() => _OptimizationResultScreenState();
}

class _OptimizationResultScreenState extends State<OptimizationResultScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<OptimizationProvider>(context, listen: false)
            .fetchOptimization(widget.lot.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.lot.cropType} Optimization'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: Consumer<OptimizationProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.results.isEmpty) {
            return const Center(child: Text('No mandi data found for this crop.'));
          }

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                color: Colors.green.shade50,
                child: Column(
                  children: [
                    const Text('Profit Optimization Engine',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 8),
                    Text('Calculated for ${widget.lot.quantity} Quintals of ${widget.lot.cropType}',
                        style: TextStyle(color: Colors.green.shade900)),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.results.length,
                  itemBuilder: (context, index) {
                    final res = provider.results[index];
                    return Card(
                      elevation: res.isBest ? 4 : 1,
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: res.isBest
                            ? BorderSide(color: Colors.green.shade700, width: 2)
                            : BorderSide.none,
                      ),
                      child: Column(
                        children: [
                          if (res.isBest)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.green.shade700,
                                borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(10), topRight: Radius.circular(10)),
                              ),
                              child: const Center(
                                child: Text('BEST PROFIT OPTION',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12)),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(res.mandiName,
                                        style: const TextStyle(
                                            fontSize: 20, fontWeight: FontWeight.bold)),
                                    Text('₹${res.netProfit.toStringAsFixed(0)}',
                                        style: TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.green.shade800)),
                                  ],
                                ),
                                const Divider(height: 24),
                                _buildDetailRow('Price per Unit', '₹${res.pricePerUnit}'),
                                _buildDetailRow('Gross Revenue', '₹${res.grossRevenue}'),
                                _buildDetailRow('Distance', '${res.distanceKm} km'),
                                const SizedBox(height: 8),
                                const Text('DEDUCTIONS:',
                                    style:
                                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red)),
                                _buildDetailRow('Transport Cost', '- ₹${res.transportCost}', color: Colors.red),
                                _buildDetailRow('Mandi Commission', '- ₹${res.commission}', color: Colors.red),
                                _buildDetailRow('Handling Fee', '- ₹${res.handlingFee}', color: Colors.red),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BestOfferScreen(lotId: widget.lot.id),
                      ),
                    ),
                    icon: const Icon(Icons.local_offer),
                    label: const Text('View Best Combined Offer (Mandi + Logistics)'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: TextStyle(fontWeight: FontWeight.w500, color: color)),
        ],
      ),
    );
  }
}
