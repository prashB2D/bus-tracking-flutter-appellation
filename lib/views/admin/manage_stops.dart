import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../models/stop.dart';
import '../../services/stop_service.dart';

class ManageStops extends StatefulWidget {
  const ManageStops({super.key});

  @override
  State<ManageStops> createState() => _ManageStopsState();
}

class _ManageStopsState extends State<ManageStops> {
  List<Stop> _stops = [];
  bool _isLoading = true;
  Completer<GoogleMapController> _mapController = Completer();
  final _nameController = TextEditingController();
  LatLng? _selectedLocation;
  Set<Marker> _markers = {};
  CameraPosition _initialCameraPosition = const CameraPosition(
    target: LatLng(28.6139, 77.2090),
    zoom: 13.0,
  );

  @override
  void initState() {
    super.initState();
    _loadStops();
  }

  Future<void> _loadStops() async {
    try {
      final stops = await StopService.getStops();
      setState(() {
        _stops = stops;
        _isLoading = false;
        _updateMarkers();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading stops: $e')),
      );
      setState(() => _isLoading = false);
    }
  }

  void _updateMarkers() {
    _markers.clear();
    
    // Add existing stops
    for (final stop in _stops) {
      _markers.add(Marker(
        markerId: MarkerId('stop_${stop.stopId}'),
        position: LatLng(stop.latitude, stop.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(title: stop.name),
      ));
    }
    
    // Add selected location marker
    if (_selectedLocation != null) {
      _markers.add(Marker(
        markerId: const MarkerId('selected_location'),
        position: _selectedLocation!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        infoWindow: const InfoWindow(title: 'New Stop Location'),
      ));
    }
  }

  Future<void> _createStop() async {
    if (_nameController.text.isEmpty || _selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter name and select location')),
      );
      return;
    }

    try {
      final stop = await StopService.createStop(
        _nameController.text,
        _selectedLocation!.latitude,
        _selectedLocation!.longitude,
      );
      
      setState(() {
        _stops.add(stop);
        _nameController.clear();
        _selectedLocation = null;
        _updateMarkers();
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stop created successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error creating stop: $e')),
      );
    }
  }

  Future<void> _deleteStop(int stopId) async {
    try {
      await StopService.deleteStop(stopId);
      setState(() {
        _stops.removeWhere((stop) => stop.stopId == stopId);
        _updateMarkers();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stop deleted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting stop: $e')),
      );
    }
  }

  Future<void> _moveCameraToLocation(LatLng location) async {
    final GoogleMapController controller = await _mapController.future;
    controller.animateCamera(CameraUpdate.newLatLngZoom(location, 15.0));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Stops'),
        backgroundColor: Colors.orange,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Row(
              children: [
                Expanded(
                  flex: 2,
                  child: GoogleMap(
                    initialCameraPosition: _initialCameraPosition,
                    markers: _markers,
                    onMapCreated: (GoogleMapController controller) {
                      _mapController.complete(controller);
                    },
                    onTap: (latlng) {
                      setState(() {
                        _selectedLocation = latlng;
                        _updateMarkers();
                      });
                    },
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Stop Name',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _createStop,
                          child: const Text('Create Stop'),
                        ),
                        const SizedBox(height: 16),
                        if (_selectedLocation != null)
                          Text(
                            'Selected: ${_selectedLocation!.latitude.toStringAsFixed(6)}, ${_selectedLocation!.longitude.toStringAsFixed(6)}',
                            style: const TextStyle(color: Colors.blue),
                          ),
                        const SizedBox(height: 16),
                        const Divider(),
                        const Text('Existing Stops:', style: TextStyle(fontWeight: FontWeight.bold)),
                        Expanded(
                          child: ListView.builder(
                            itemCount: _stops.length,
                            itemBuilder: (context, index) {
                              final stop = _stops[index];
                              return ListTile(
                                leading: const Icon(Icons.location_on, color: Colors.red),
                                title: Text(stop.name),
                                subtitle: Text('${stop.latitude.toStringAsFixed(6)}, ${stop.longitude.toStringAsFixed(6)}'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteStop(stop.stopId),
                                ),
                                onTap: () {
                                  _moveCameraToLocation(LatLng(stop.latitude, stop.longitude));
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}