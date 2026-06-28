import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const FleetRouteApp());
}

class FleetRouteApp extends StatelessWidget {
  const FleetRouteApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Food Delivery',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      ),
      home: const LoginScreen(),
    );
  }
}
