import 'package:flutter/material.dart';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class HackathonDemoScreen extends StatefulWidget {
  const HackathonDemoScreen({Key? key}) : super(key: key);

  @override
  State<HackathonDemoScreen> createState() => _HackathonDemoScreenState();
}

class _HackathonDemoScreenState extends State<HackathonDemoScreen> with SingleTickerProviderStateMixin {
  // Step tracking
  int currentStep = 0;
  
  // Crop data
  String cropType = 'Wheat';
  double quantity = 100;
  
  // Mandi data
  List<MandiOffer> mandis = [
    MandiOffer('Delhi Mandi', 2500, 2.5, 500, 50),
    MandiOffer('Jaipur Mandi', 2400, 3.0, 600, 80),
    MandiOffer('Mumbai Mandi', 2600, 2.0, 700, 120),
  ];
  
  // Live bidding
  List<LiveBid> liveBids = [];
  double animatedProfit = 0;
  late AnimationController _controller;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('FPIS - Live Demo'),
        backgroundColor: Colors.green[700],
        actions: [
          Chip(
            label: Text('Step ${currentStep + 1}/4'),
            backgroundColor: Colors.white,
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: IndexedStack(
        index: currentStep,
        children: [
          _buildStep1CropEntry(),
          _buildStep2ProfitComparison(),
          _buildStep3LiveBidding(),
          _buildStep4TransactionSecure(),
        ],
      ),
      bottomNavigationBar: _buildNavigationBar(),
    );
  }

  // STEP 1: Crop Entry
  Widget _buildStep1CropEntry() {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        padding: const EdgeInsets.all(24),
        child: Card(
          elevation: 8,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.agriculture, size: 64, color: Colors.green),
                const SizedBox(height: 16),
                const Text(
                  'Enter Your Crop Details',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 32),
                DropdownButtonFormField<String>(
                  value: cropType,
                  decoration: const InputDecoration(labelText: 'Crop Type'),
                  items: ['Wheat', 'Rice', 'Cotton'].map((crop) {
                    return DropdownMenuItem(value: crop, child: Text(crop));
                  }).toList(),
                  onChanged: (val) => setState(() => cropType = val!),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: quantity.toString(),
                  decoration: const InputDecoration(labelText: 'Quantity (Quintals)'),
                  keyboardType: TextInputType.number,
                  onChanged: (val) => quantity = double.tryParse(val) ?? 100,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => setState(() => currentStep = 1),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: const Text('Calculate Net Profit', style: TextStyle(fontSize: 18)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // STEP 2: Profit Comparison
  Widget _buildStep2ProfitComparison() {
    mandis.sort((a, b) => b.calculateProfit(quantity).compareTo(a.calculateProfit(quantity)));
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text(
            '🎯 Net Profit Comparison',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'For $quantity quintals of $cropType',
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ...mandis.asMap().entries.map((entry) {
            int idx = entry.key;
            MandiOffer mandi = entry.value;
            bool isBest = idx == 0;
            
            return Card(
              elevation: isBest ? 8 : 2,
              margin: const EdgeInsets.only(bottom: 16),
              color: isBest ? Colors.green[50] : Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            if (isBest) const Icon(Icons.star, color: Colors.amber, size: 28),
                            const SizedBox(width: 8),
                            Text(
                              mandi.name,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: isBest ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '₹${mandi.calculateProfit(quantity).toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: isBest ? Colors.green[700] : Colors.black,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    _buildDetailRow('Price/Quintal', '₹${mandi.price}'),
                    _buildDetailRow('Commission', '${mandi.commission}%'),
                    _buildDetailRow('Transport Cost', '₹${mandi.calculateTransport(quantity).toStringAsFixed(0)}'),
                    _buildDetailRow('Total Deductions', '₹${mandi.calculateDeductions(quantity).toStringAsFixed(0)}', isRed: true),
                  ],
                ),
              ),
            );
          }).toList(),
          const SizedBox(height: 16),
          const Text(
            '💡 But wait... What if mandis compete on commission?',
            style: TextStyle(fontSize: 18, fontStyle: FontStyle.italic),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // STEP 3: Live Bidding (KILLER FEATURE)
  Widget _buildStep3LiveBidding() {
    double bestProfit = mandis.first.calculateProfit(quantity);
    if (liveBids.isNotEmpty) {
      bestProfit = liveBids.map((b) => b.calculateProfit(quantity, mandis.first.price, mandis.first.distanceKm)).reduce(max);
    }
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text(
            '🔥 LIVE REVERSE BIDDING',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.red),
          ),
          const SizedBox(height: 8),
          const Text(
            'Mandis compete to lower commission',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          
          // Current Best Profit Display
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green[400]!, Colors.green[700]!],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Text(
                  'CURRENT BEST PROFIT',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  '₹${bestProfit.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Live Bids
          if (liveBids.isNotEmpty) ...[
            const Text(
              'LIVE BIDS',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...liveBids.map((bid) {
              double profit = bid.calculateProfit(quantity, mandis.first.price, mandis.first.distanceKm);
              return Card(
                color: Colors.blue[50],
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.blue,
                    child: Icon(Icons.store, color: Colors.white),
                  ),
                  title: Text('Agent ${bid.agentId}'),
                  subtitle: Text('Commission: ${bid.commission}%'),
                  trailing: Text(
                    '₹${profit.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                ),
              );
            }).toList(),
          ],
          
          const SizedBox(height: 24),
          
          // Simulate Bid Button
          ElevatedButton.icon(
            onPressed: _simulateBid,
            icon: const Icon(Icons.add),
            label: const Text('Simulate Agent Bid'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  // STEP 4: Transaction Secure
  Widget _buildStep4TransactionSecure() {
    String hash = _generateHash();
    
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        padding: const EdgeInsets.all(24),
        child: Card(
          elevation: 8,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, size: 80, color: Colors.green),
                const SizedBox(height: 16),
                const Text(
                  'Transaction Secured!',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      const Text('Blockchain Hash:', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(
                        hash,
                        style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Chip(
                  label: Text('Blockchain-Ready Architecture'),
                  backgroundColor: Colors.blue,
                  labelStyle: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isRed = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isRed ? Colors.red : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (currentStep > 0)
            ElevatedButton(
              onPressed: () => setState(() => currentStep--),
              child: const Text('Back'),
            )
          else
            const SizedBox(),
          if (currentStep < 3)
            ElevatedButton(
              onPressed: () => setState(() => currentStep++),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('Next'),
            )
          else
            ElevatedButton(
              onPressed: () => setState(() {
                currentStep = 0;
                liveBids.clear();
              }),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: const Text('Restart Demo'),
            ),
        ],
      ),
    );
  }

  void _simulateBid() {
    double newCommission = (Random().nextDouble() * 1.5) + 0.5; // 0.5% to 2%
    setState(() {
      liveBids.add(LiveBid(liveBids.length + 1, newCommission, 300));
      liveBids.sort((a, b) => a.commission.compareTo(b.commission));
    });
    
    // Show profit increase
    _showProfitIncrease();
  }

  void _showProfitIncrease() {
    double oldProfit = mandis.first.calculateProfit(quantity);
    double newProfit = liveBids.first.calculateProfit(quantity, mandis.first.price, mandis.first.distanceKm);
    double increase = newProfit - oldProfit;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🎉 Profit Increased!'),
        content: Text(
          'You just earned ₹${increase.toStringAsFixed(0)} MORE\nthrough commission competition!',
          style: const TextStyle(fontSize: 18),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Amazing!'),
          ),
        ],
      ),
    );
  }

  String _generateHash() {
    String data = '$cropType-$quantity-${DateTime.now().millisecondsSinceEpoch}';
    return sha256.convert(utf8.encode(data)).toString().substring(0, 32);
  }
}

// Models
class MandiOffer {
  final String name;
  final double price;
  final double commission;
  final double handlingFee;
  final double distanceKm;

  MandiOffer(this.name, this.price, this.commission, this.handlingFee, this.distanceKm);

  double calculateTransport(double quantity) => distanceKm * 8 * quantity;
  double calculateCommission(double quantity) => (price * quantity * commission) / 100;
  double calculateDeductions(double quantity) => calculateTransport(quantity) + calculateCommission(quantity) + handlingFee;
  double calculateProfit(double quantity) => (price * quantity) - calculateDeductions(quantity);
}

class LiveBid {
  final int agentId;
  final double commission;
  final double handlingFee;

  LiveBid(this.agentId, this.commission, this.handlingFee);

  double calculateProfit(double quantity, double price, double distanceKm) {
    double transport = distanceKm * 8 * quantity;
    double comm = (price * quantity * commission) / 100;
    return (price * quantity) - (transport + comm + handlingFee);
  }
}
