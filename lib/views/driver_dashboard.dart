import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/background_location_service.dart';
import '../services/bus_service.dart';
import '../models/bus.dart';

class DriverDashboard extends StatefulWidget {
  const DriverDashboard({super.key});

  @override
  State<DriverDashboard> createState() => _DriverDashboardState();
}

class _DriverDashboardState extends State<DriverDashboard> {
  List<Bus> _buses = [];
  Bus? _selectedBus;
  bool _isLoading = true;
  bool _isTracking = false;

  @override
  void initState() {
    super.initState();
    _loadBuses();
  }

  Future<void> _loadBuses() async {
    try {
      final buses = await BusService.getBuses();
      setState(() {
        _buses = buses;
        _isLoading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading buses: $e')),
      );
      setState(() => _isLoading = false);
    }
  }

  Future<void> _startTracking() async {
    if (_selectedBus == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a bus first')),
      );
      return;
    }

    try {
      await BackgroundLocationService.startTracking(_selectedBus!.busId);
      setState(() {
        _isTracking = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location tracking started')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error starting tracking: $e')),
      );
    }
  }

  void _stopTracking() {
    BackgroundLocationService.stopTracking();
    setState(() {
      _isTracking = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Location tracking stopped')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Dashboard'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              if (_isTracking) {
                _stopTracking();
              }
              await AuthService.logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Your Bus',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  
                  // Bus Selection
                  DropdownButtonFormField<Bus>(
                    value: _selectedBus,
                    items: _buses.map((bus) {
                      return DropdownMenuItem(
                        value: bus,
                        child: Text('${bus.busNumber} (${bus.color})'),
                      );
                    }).toList(),
                    onChanged: (bus) => setState(() => _selectedBus = bus),
                    decoration: const InputDecoration(
                      labelText: 'Select Bus',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Tracking Controls
                  Center(
                    child: Column(
                      children: [
                        Icon(
                          _isTracking ? Icons.location_on : Icons.location_off,
                          size: 64,
                          color: _isTracking ? Colors.green : Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _isTracking ? 'Tracking Active' : 'Tracking Inactive',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _isTracking ? Colors.green : Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        if (!_isTracking)
                          ElevatedButton.icon(
                            onPressed: _startTracking,
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('Start Tracking'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            ),
                          )
                        else
                          ElevatedButton.icon(
                            onPressed: _stopTracking,
                            icon: const Icon(Icons.stop),
                            label: const Text('Stop Tracking'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            ),
                          ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Status Information
                  if (_isTracking && BackgroundLocationService.lastPosition != null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Current Location',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text('Latitude: ${BackgroundLocationService.lastPosition!.latitude.toStringAsFixed(6)}'),
                            Text('Longitude: ${BackgroundLocationService.lastPosition!.longitude.toStringAsFixed(6)}'),
                            Text('Speed: ${BackgroundLocationService.lastPosition!.speed?.toStringAsFixed(1) ?? '0.0'} km/h'),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  @override
  void dispose() {
    if (_isTracking) {
      BackgroundLocationService.stopTracking();
    }
    super.dispose();
  }
}