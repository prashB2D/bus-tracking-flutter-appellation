import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mark_gps5/screens/login_screen.dart';
import 'services/auth_service.dart';
import 'package:mark_gps5/views/admin_dashboard.dart';  // CORRECT - file is in views/
import 'package:mark_gps5/views/driver_dashboard.dart';
import 'package:mark_gps5/views/student_dashboard.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: AuthService.isLoggedIn(),
      builder: (context, AsyncSnapshot<bool> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const MaterialApp(
            home: Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          );
        } else {
          return MaterialApp(
            title: 'Bus Tracker',
            theme: ThemeData(
              primarySwatch: Colors.blue,
              useMaterial3: true,
            ),
            home: snapshot.data == true 
                ? FutureBuilder(
                    future: AuthService.getRole(),
                    builder: (context, AsyncSnapshot<String?> roleSnapshot) {
                      if (roleSnapshot.connectionState == ConnectionState.waiting) {
                        return const Scaffold(body: Center(child: CircularProgressIndicator()));
                      }
                      
                      final role = roleSnapshot.data?.toUpperCase();
                      if (role == 'ADMIN') {
                        return const AdminDashboard();
                      } else if (role == 'DRIVER') {
                        return const DriverDashboard();
                      } else if (role == 'STUDENT') {
                        return const StudentDashboard();
                      } else {
                        return const LoginScreen();
                      }
                    },
                  )
                : const LoginScreen(),
            debugShowCheckedModeBanner: false,
          );
        }
      },
    );
  }
}