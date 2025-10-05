import 'package:flutter/material.dart';
import '../../models/bus.dart';
import '../../services/bus_service.dart';

class ManageBuses extends StatefulWidget {
  const ManageBuses({super.key});

  @override
  State<ManageBuses> createState() => _ManageBusesState();
}

class _ManageBusesState extends State<ManageBuses> {
  List<Bus> _buses = [];
  bool _isLoading = true;
  final _formKey = GlobalKey<FormState>();
  final _busNumberController = TextEditingController();
  final _colorController = TextEditingController();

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

  Future<void> _createBus() async {
    if (_formKey.currentState!.validate()) {
      try {
        final bus = await BusService.createBus(
          _busNumberController.text,
          _colorController.text,
        );
        
        setState(() {
          _buses.add(bus);
          _busNumberController.clear();
          _colorController.clear();
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bus created successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error creating bus: $e')),
        );
      }
    }
  }

  Future<void> _deleteBus(int busId) async {
    try {
      await BusService.deleteBus(busId);
      setState(() {
        _buses.removeWhere((bus) => bus.busId == busId);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bus deleted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting bus: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Buses'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Create Bus Form
                Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _busNumberController,
                            decoration: const InputDecoration(
                              labelText: 'Bus Number',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter bus number';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _colorController,
                            decoration: const InputDecoration(
                              labelText: 'Color',
                              border: OutlineInputBorder(),
                              hintText: 'e.g., Red, Blue, #FF0000',
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter bus color';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _createBus,
                            child: const Text('Create Bus'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Buses List
                Expanded(
                  child: ListView.builder(
                    itemCount: _buses.length,
                    itemBuilder: (context, index) {
                      final bus = _buses[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getColorFromString(bus.color),
                          child: const Icon(Icons.directions_bus, color: Colors.white),
                        ),
                        title: Text(bus.busNumber),
                        subtitle: Text(bus.color),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteBus(bus.busId),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Color _getColorFromString(String colorString) {
    try {
      return Color(int.parse(colorString.replaceFirst('#', ''), radix: 16) + 0xFF000000);
    } catch (e) {
      // Default color if parsing fails
      return Colors.blue;
    }
  }

  @override
  void dispose() {
    _busNumberController.dispose();
    _colorController.dispose();
    super.dispose();
  }
}