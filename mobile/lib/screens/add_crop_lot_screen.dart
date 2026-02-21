import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/farmer_provider.dart';
import '../services/location_service.dart';

class AddCropLotScreen extends StatefulWidget {
  const AddCropLotScreen({super.key});

  @override
  State<AddCropLotScreen> createState() => _AddCropLotScreenState();
}

class _AddCropLotScreenState extends State<AddCropLotScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cropTypeController = TextEditingController();
  final _quantityController = TextEditingController();
  final _locationController = TextEditingController();
  String? _selectedGrade;
  bool _storageAvailable = false;
  final LocationService _locationService = LocationService();
  bool _fetchingLocation = false;

  final List<String> _grades = ['A (Export)', 'B (Premium)', 'C (Standard)', 'D (Low)'];

  @override
  void initState() {
    super.initState();
    // Fetch location in background without blocking
    _fetchLocation().catchError((_) {});
  }

  Future<void> _fetchLocation() async {
    if (!mounted) return;
    setState(() => _fetchingLocation = true);
    try {
      final locationData = await _locationService.getCurrentLocation().timeout(
        const Duration(seconds: 3),
        onTimeout: () => null,
      );
      if (locationData != null && mounted) {
        _locationController.text = locationData['location'];
      }
    } catch (e) {
      // Silently fail
    }
    if (mounted) {
      setState(() => _fetchingLocation = false);
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final farmerProvider = Provider.of<FarmerProvider>(context, listen: false);
    final success = await farmerProvider.addLot(
      cropType: _cropTypeController.text,
      quantity: double.parse(_quantityController.text),
      grade: _selectedGrade,
      location: _locationController.text,
      storageAvailable: _storageAvailable,
    );

    if (success) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Crop lot added successfully!'), backgroundColor: Colors.green),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to add crop lot.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Crop Lot')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _cropTypeController,
                decoration: const InputDecoration(
                  labelText: 'Crop Type',
                  hintText: 'e.g. Wheat, Rice, Cotton',
                  prefixIcon: Icon(Icons.eco),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quantity (Quintals)',
                  prefixIcon: Icon(Icons.scale),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Required';
                  if (double.tryParse(val) == null) return 'Invalid number';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _selectedGrade,
                decoration: const InputDecoration(
                  labelText: 'Quality Grade',
                  prefixIcon: Icon(Icons.grade),
                ),
                items: _grades.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                onChanged: (val) => setState(() => _selectedGrade = val),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: 'Location',
                  hintText: 'Village or Mandi location',
                  prefixIcon: const Icon(Icons.location_on),
                  suffixIcon: _fetchingLocation
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : IconButton(
                          icon: const Icon(Icons.my_location),
                          onPressed: _fetchLocation,
                        ),
                ),
              ),
              const SizedBox(height: 20),
              SwitchListTile(
                title: const Text('Is Cold Storage Available?'),
                subtitle: const Text('Helps in better pricing for perishables'),
                value: _storageAvailable,
                onChanged: (val) => setState(() => _storageAvailable = val),
                activeColor: Colors.green,
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: Consumer<FarmerProvider>(
                  builder: (context, provider, _) {
                    return ElevatedButton(
                      onPressed: provider.isLoading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        foregroundColor: Colors.white,
                      ),
                      child: provider.isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Post Crop Lot', style: TextStyle(fontSize: 16)),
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
