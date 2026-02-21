import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';
import 'farmer_dashboard_screen.dart';
import 'agent_dashboard_screen.dart';
import 'logistics_dashboard_screen.dart';
import 'hackathon_demo_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;

    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // Role-based redirect
    switch (user.role) {
      case UserRole.farmer:
        return const FarmerDashboardScreen();
      case UserRole.agent:
        return const AgentDashboardScreen();
      case UserRole.logistics:
        return const LogisticsDashboardScreen();
      case UserRole.admin:
        return _buildPlaceholderDashboard(context, 'Admin Dashboard');
    }
  }

  Widget _buildPlaceholderDashboard(BuildContext context, String title) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Provider.of<AuthProvider>(context, listen: false).logout(),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.construction, size: 64, color: Colors.orange),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Text('Under Construction - Final Phase'),
          ],
        ),
      ),
    );
  }
}
