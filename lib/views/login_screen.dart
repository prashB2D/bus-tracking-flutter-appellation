// // // lib/views/login_screen.dart

// // import 'package:flutter/material.dart';
// // import '../services/auth_service.dart';

// // class LoginScreen extends StatefulWidget {
// //   const LoginScreen({super.key});

// //   @override
// //   State<LoginScreen> createState() => _LoginScreenState();
// // }

// // class _LoginScreenState extends State<LoginScreen> {
// //   // Controller for the text fields
// //   final _usernameController = TextEditingController();
// //   final _passwordController = TextEditingController();

// //   // Variable to hold the selected role
// //   String _selectedRole = 'student'; // Default selection

// //   // Variable to show loading indicator
// //   bool _isLoading = false;

// //   // List of roles for the dropdown
// //   final List<String> _roles = ['admin', 'driver', 'student'];

// //   // Function to handle the login process
// //   Future<void> _login() async {
// //     // Get the input from text fields
// //     final username = _usernameController.text.trim();
// //     final password = _passwordController.text.trim();

// //     // Basic validation
// //     if (username.isEmpty || password.isEmpty) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text('Please enter both username and password')),
// //       );
// //       return;
// //     }

// //     setState(() {
// //       _isLoading = true; // Show loading indicator
// //     });

// //     try {
// //       // Call the AuthService to login
// //       final user = await AuthService.login(username, password, _selectedRole);
      
// //       // If login is successful, navigate to the home screen based on role
// //       // We will set up this navigation later
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text('Login successful! Welcome ${user?.name}')),
// //       );
// //       print('Logged in as: ${user?.role}');
      
// //       // TODO: Navigate to the appropriate home screen (Admin, Driver, Student)
      
// //     } catch (e) {
// //       // If login fails, show an error message
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text('Login failed: $e')),
// //       );
// //     } finally {
// //       setState(() {
// //         _isLoading = false; // Hide loading indicator
// //       });
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text('Bus Tracker Login'),
// //       ),
// //       body: Padding(
// //         padding: const EdgeInsets.all(16.0),
// //         child: Column(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             // Role Selection Dropdown
// //             DropdownButtonFormField<String>(
// //               value: _selectedRole,
// //               items: _roles.map((String role) {
// //                 return DropdownMenuItem<String>(
// //                   value: role,
// //                   child: Text(role.toUpperCase()),
// //                 );
// //               }).toList(),
// //               onChanged: (String? newValue) {
// //                 setState(() {
// //                   _selectedRole = newValue!;
// //                 });
// //               },
// //               decoration: const InputDecoration(
// //                 labelText: 'Select Role',
// //                 border: OutlineInputBorder(),
// //               ),
// //             ),
// //             const SizedBox(height: 20),

// //             // Username Text Field
// //             TextField(
// //               controller: _usernameController,
// //               decoration: const InputDecoration(
// //                 labelText: 'Username',
// //                 border: OutlineInputBorder(),
// //                 prefixIcon: Icon(Icons.person),
// //               ),
// //             ),
// //             const SizedBox(height: 16),

// //             // Password Text Field
// //             TextField(
// //               controller: _passwordController,
// //               obscureText: true,
// //               decoration: const InputDecoration(
// //                 labelText: 'Password',
// //                 border: OutlineInputBorder(),
// //                 prefixIcon: Icon(Icons.lock),
// //               ),
// //             ),
// //             const SizedBox(height: 24),

// //             // Login Button
// //             _isLoading
// //                 ? const CircularProgressIndicator() // Show loader when logging in
// //                 : ElevatedButton(
// //                     onPressed: _login,
// //                     style: ElevatedButton.styleFrom(
// //                       minimumSize: const Size(double.infinity, 50),
// //                     ),
// //                     child: const Text('LOGIN'),
// //                   ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   @override
// //   void dispose() {
// //     // Clean up the controllers when the widget is disposed
// //     _usernameController.dispose();
// //     _passwordController.dispose();
// //     super.dispose();
// //   }
// // }

// import 'package:flutter/material.dart';
// import '../services/auth_service.dart';
// import 'package:bus_tracker/views/admin_dashboard.dart';
// import 'package:bus_tracker/views/driver_dashboard.dart';
// import 'package:bus_tracker/views/student_dashboard.dart';
// // ...existing code...
// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   // Controller for the text fields
//   final _userIdController = TextEditingController(); // CHANGED: username to userId
//   final _passwordController = TextEditingController();

//   // Variable to show loading indicator
//   bool _isLoading = false;

//   // Function to handle the login process
//   Future<void> _login() async {
//     // Get the input from text fields
//     final userId = _userIdController.text.trim(); // CHANGED: username to userId
//     final password = _passwordController.text.trim();

//     // Basic validation
//     if (userId.isEmpty || password.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please enter both User ID and password')),
//       );
//       return;
//     }

//     setState(() {
//       _isLoading = true; // Show loading indicator
//     });

//     try {
//       // Call the AuthService to login - REMOVED role parameter
//       final user = await AuthService.login(userId, password);
      
//       // If login is successful, navigate to the home screen based on role
//       _navigateBasedOnRole(user?.role);
      
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Login successful! Welcome ${user?.username}')),
//       );
//       print('Logged in as: ${user?.role}');
      
//     } catch (e) {
//       // If login fails, show an error message
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Login failed: $e')),
//       );
//     } finally {
//       setState(() {
//         _isLoading = false; // Hide loading indicator
//       });
//     }
//   }

//   // Navigate to appropriate screen based on role
// void _navigateBasedOnRole(String? role) {
//   if (role == null) return;
  
//   switch (role.toUpperCase()) {
//     case 'ADMIN':
//       Navigator.pushReplacement(context, 
//           MaterialPageRoute(builder: (context) => AdminDashboard()));
//       break;
//     case 'DRIVER':
//       Navigator.pushReplacement(context, 
//           MaterialPageRoute(builder: (context) => DriverDashboard()));
//       break;
//     case 'STUDENT':
//       Navigator.pushReplacement(context, 
//           MaterialPageRoute(builder: (context) => StudentDashboard()));
//       break;
//   }
// }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Bus Tracker Login'),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             // User ID Text Field - CHANGED: Username to User ID
//             TextField(
//               controller: _userIdController,
//               decoration: const InputDecoration(
//                 labelText: 'User ID', // CHANGED
//                 border: OutlineInputBorder(),
//                 prefixIcon: Icon(Icons.person),
//                 hintText: 'Enter your user ID (e.g., superadmin, driver1)',
//               ),
//             ),
//             const SizedBox(height: 16),

//             // Password Text Field
//             TextField(
//               controller: _passwordController,
//               obscureText: true,
//               decoration: const InputDecoration(
//                 labelText: 'Password',
//                 border: OutlineInputBorder(),
//                 prefixIcon: Icon(Icons.lock),
//               ),
//             ),
//             const SizedBox(height: 24),

//             // Info Text - REMOVED role selection, added info
//             const Text(
//               'Your role is automatically determined by your user ID',
//               style: TextStyle(color: Colors.grey, fontSize: 12),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 16),

//             // Login Button
//             _isLoading
//                 ? const CircularProgressIndicator()
//                 : ElevatedButton(
//                     onPressed: _login,
//                     style: ElevatedButton.styleFrom(
//                       minimumSize: const Size(double.infinity, 50),
//                     ),
//                     child: const Text('LOGIN'),
//                   ),

//             // Example User IDs Hint
//             const SizedBox(height: 20),
//             const Card(
//               child: Padding(
//                 padding: EdgeInsets.all(12.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Example User IDs:',
//                       style: TextStyle(fontWeight: FontWeight.bold),
//                     ),
//                     SizedBox(height: 8),
//                     Text('superadmin (ADMIN)'),
//                     Text('driver1 (DRIVER)'), 
//                     Text('student1 (STUDENT)'),
//                     SizedBox(height: 4),
//                     Text(
//                       'Password: Check your database',
//                       style: TextStyle(fontSize: 10, color: Colors.grey),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     // Clean up the controllers when the widget is disposed
//     _userIdController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }
// }