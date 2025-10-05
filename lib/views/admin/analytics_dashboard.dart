import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/bus_service.dart';
import '../../services/user_service.dart';
import '../../models/bus.dart';
import '../../models/user.dart';
import 'package:mark_gps5/views/admin/manage_buses.dart';
import 'package:mark_gps5/views/admin/manage_users.dart';
import 'package:mark_gps5/views/admin/manage_stops.dart';



class AnalyticsDashboard extends StatefulWidget {
  const AnalyticsDashboard({super.key});

  @override
  State<AnalyticsDashboard> createState() => _AnalyticsDashboardState();
}

class _AnalyticsDashboardState extends State<AnalyticsDashboard> {
  int _totalBuses = 0;
  int _totalDrivers = 0;
  int _totalStudents = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAnalyticsData();
  }

  Future<void> _loadAnalyticsData() async {
    try {
      final results = await Future.wait([
        BusService.getBuses(),
        UserService.getDrivers(),
        UserService.getStudents(),
      ]);

      setState(() {
        _totalBuses = results[0].length;
        _totalDrivers = results[1].length;
        _totalStudents = results[2].length;
        _isLoading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading analytics: $e')),
      );
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics Dashboard'),
        backgroundColor: Colors.purple,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'System Overview',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  // Statistics Cards
                  Row(
                    children: [
                      _buildStatCard(
                        title: 'Total Buses',
                        value: _totalBuses,
                        icon: Icons.directions_bus,
                        color: Colors.blue,
                      ),
                      const SizedBox(width: 16),
                      _buildStatCard(
                        title: 'Total Drivers',
                        value: _totalDrivers,
                        icon: Icons.person,
                        color: Colors.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildStatCard(
                        title: 'Total Students',
                        value: _totalStudents,
                        icon: Icons.school,
                        color: Colors.orange,
                      ),
                      const SizedBox(width: 16),
                      _buildStatCard(
                        title: 'Active Trips',
                        value: 3, // Placeholder
                        icon: Icons.directions,
                        color: Colors.red,
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),
                  const Text(
                    'Quick Actions',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Quick Action Buttons
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildQuickActionButton(
                        icon: Icons.add,
                        label: 'Add Bus',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => ManageBuses()),
                          );
                        },
                      ),
                      _buildQuickActionButton(
                        icon: Icons.person_add,
                        label: 'Add Driver',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => ManageUsers()),
                          );
                        },
                      ),
                      _buildQuickActionButton(
                        icon: Icons.location_on,
                        label: 'View Stops',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => ManageStops()),
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),
                  const Text(
                    'Recent Activity',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Recent Activity Placeholder
                  Expanded(
                    child: ListView(
                      children: [
                        _buildActivityItem('New bus "BUS-001" added', '2 minutes ago'),
                        _buildActivityItem('Driver "driver1" created', '5 minutes ago'),
                        _buildActivityItem('Stop "Main Gate" updated', '10 minutes ago'),
                        _buildActivityItem('Student "student1" registered', '15 minutes ago'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Card(
        color: color.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 30, color: color),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                value.toString(),
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.purple[50],
        foregroundColor: Colors.purple,
      ),
    );
  }

  Widget _buildActivityItem(String activity, String time) {
    return ListTile(
      leading: const Icon(Icons.circle, size: 8, color: Colors.green),
      title: Text(activity),
      subtitle: Text(time, style: const TextStyle(fontSize: 12)),
    );
  }
}
