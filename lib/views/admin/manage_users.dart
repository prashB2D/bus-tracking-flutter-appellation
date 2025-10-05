import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../services/user_service.dart';
import '../../services/bus_service.dart';
import '../../models/bus.dart';

class ManageUsers extends StatefulWidget {
  const ManageUsers({super.key});

  @override
  State<ManageUsers> createState() => _ManageUsersState();
}

class _ManageUsersState extends State<ManageUsers> {
  List<User> _drivers = [];
  List<User> _students = [];
  List<Bus> _buses = [];
  bool _isLoading = true;
  int _selectedTab = 0; // 0: Drivers, 1: Students

  final _userIdController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  Bus? _selectedBus;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        UserService.getDrivers(),
        UserService.getStudents(),
        BusService.getBuses(),
      ]);

      setState(() {
        _drivers = results[0] as List<User>;
        _students = results[1] as List<User>;
        _buses = results[2] as List<Bus>;
        _isLoading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading data: $e')),
      );
      setState(() => _isLoading = false);
    }
  }

  Future<void> _createUser(bool isDriver) async {
    if (_userIdController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter user ID and password')),
      );
      return;
    }

    try {
      User newUser;
      if (isDriver) {
        newUser = await UserService.createDriver(
          _userIdController.text,
          _passwordController.text,
          _nameController.text,
        );
      } else {
        newUser = await UserService.createStudent(
          _userIdController.text,
          _passwordController.text,
          _nameController.text,
        );
      }

      setState(() {
        if (isDriver) {
          _drivers.add(newUser);
        } else {
          _students.add(newUser);
        }
        _userIdController.clear();
        _passwordController.clear();
        _nameController.clear();
        _selectedBus = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User created successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error creating user: $e')),
      );
    }
  }

  Future<void> _deleteUser(String userId, bool isDriver) async {
    try {
      await UserService.deleteUser(userId);
      setState(() {
        if (isDriver) {
          _drivers.removeWhere((user) => user.id == userId);
        } else {
          _students.removeWhere((user) => user.id == userId);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User deleted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting user: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Users')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Tab Selection
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => setState(() => _selectedTab = 0),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _selectedTab == 0 ? Colors.blue : Colors.grey,
                        ),
                        child: const Text('Drivers'),
                      ),
                    ),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => setState(() => _selectedTab = 1),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _selectedTab == 1 ? Colors.green : Colors.grey,
                        ),
                        child: const Text('Students'),
                      ),
                    ),
                  ],
                ),

                // Create User Form
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _userIdController,
                        decoration: const InputDecoration(
                          labelText: 'User ID',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Name (Optional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      if (_selectedTab == 0) ...[
                        const SizedBox(height: 10),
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
                            labelText: 'Assign Bus (Optional)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () => _createUser(_selectedTab == 0),
                        child: Text('Create ${_selectedTab == 0 ? 'Driver' : 'Student'}'),
                      ),
                    ],
                  ),
                ),

                // Users List
                Expanded(
                  child: ListView.builder(
                    itemCount: _selectedTab == 0 ? _drivers.length : _students.length,
                    itemBuilder: (context, index) {
                      final user = _selectedTab == 0 ? _drivers[index] : _students[index];
                      return ListTile(
                        leading: Icon(
                          _selectedTab == 0 ? Icons.person : Icons.school,
                          color: _selectedTab == 0 ? Colors.blue : Colors.green,
                        ),
                        title: Text(user.username),
                        subtitle: Text(user.name.isNotEmpty ? user.name : 'No name provided'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteUser(user.id, _selectedTab == 0),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  @override
  void dispose() {
    _userIdController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }
}
